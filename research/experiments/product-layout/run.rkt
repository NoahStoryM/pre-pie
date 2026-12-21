#lang racket/base
(require racket/cmdline racket/file racket/list racket/match racket/port
         racket/runtime-path racket/string racket/system
         pre-racket pre-racket/eval "lower.rkt"
         (only-in "../../../main.rkt" exn:fail:pre-pie?))

(define-runtime-path fixture "layout.pp")
(define out (command-line #:args (out) out))
(make-directory* out)
(define (same! who actual expected)
  (unless (equal? actual expected)
    (error who "expected ~s, got ~s" expected actual)))
(define (tool name)
  (or (find-executable-path name) (error 'replay "tool missing: ~a" name)))
(define (run-tool command . args)
  (unless (apply system* command args)
    (error 'replay "tool failed: ~a" command)))

(define (Ty source-type)
  (match source-type
    ['Word 'i32]
    ['Null '(List)]
    [(list 'Pair a b) (list 'List (Ty a) (Ty b))]
    [_ (error 'shape "unrepresented shape: ~s" source-type)]))
(define (arity t)
  (match t
    ['Word 1]
    ['Null 0]
    [(list 'Pair a b) (+ (arity a) (arity b))]
    [_ (error 'shape "unrepresented shape: ~s" t)]))
;; This ordered pairing operation builds both nested expressions and patterns.
(define (nest t leaves)
  (same! 'arity (length leaves) (arity t))
  (match t
    ['Word (car leaves)]
    ['Null '(list)]
    [(list 'Pair a b)
     (split-at/form a b leaves)]))
(define (split-at/form a b leaves)
  (define-values (left right) (split-at leaves (arity a)))
  (list 'list (nest a left) (nest b right)))

(define (leaf-names prefix n)
  (for/list ([i (in-range n)]) (string->symbol (format "~a~a" prefix i))))
(define (channel n) (cons 'Values (make-list n 'i32)))
(define (flat-program n result-width permutation sample)
  (define ins (leaf-names "a" n))
  (list (list ': 'layout-map (append '(→) (make-list n 'i32) (list (channel result-width))))
        (list 'define (cons 'layout-map ins)
              (cons 'values (map (lambda (i) (list-ref ins i)) permutation)))
        (list ': 'probe (list '→ (channel result-width)))
        (list 'define '(probe) (cons 'layout-map sample))
        '(provide probe)))
(define (nested-program domain range permutation sample)
  (define ins (leaf-names "a" (arity domain)))
  (define outs (leaf-names "b" (arity range)))
  (list (list ': 'layout-map (list '→ (Ty domain) (Ty range)))
        (list 'define '(layout-map p)
              (list 'match-define (nest domain ins) 'p)
              (nest range (map (lambda (i) (list-ref ins i)) permutation)))
        (list ': 'probe (list '→ (channel (arity range))))
        (list 'define '(probe)
              (list 'match-define (nest range outs) (list 'layout-map (nest domain sample)))
              (cons 'values outs))
        '(provide probe)))

(define (source-file stem ds)
  (define file (build-path out (string-append stem ".rkt")))
  (call-with-output-file file #:exists 'truncate/replace
    (lambda (port)
      (displayln "#lang pre-racket/base" port)
      (for ([d ds]) (write d port) (newline port))))
  file)
(define (run-target stem ds expected)
  (source-file stem ds)
  (define sd (map (lambda (d) (datum->syntax #f d)) ds))
  (define c (compile-pre-racket-checked sd #:tier 'base))
  (same! 'path-a (eval-pre-racket-export c 'probe) (eval-ok expected))
  (for/list ([opt? '(#f #t)])
    (define basename (string-append stem (if opt? "-opt" "-unopt")))
    (define wat (build-path out (string-append basename ".wat")))
    (define wasm (build-path out (string-append basename ".wasm")))
    (define text (compile-pre-racket sd #:tier 'base #:opt? opt?))
    (display-to-file text wat #:exists 'truncate/replace)
    (run-tool (tool "wat2wasm") wat "-o" wasm)
    (run-tool (tool "wasm-validate") wasm)
    (define observed (open-output-string))
    (parameterize ([current-output-port observed])
      (run-tool (tool "wasm-interp") wasm "--run-all-exports"))
    (same! 'wasm
           (string-trim (get-output-string observed))
           (string-trim
            (string-append "probe() => "
             (string-join
              (map (lambda (v) (format "i32:~a" (bitwise-and v #xffffffff))) expected) ", "))))
    (list text (file->bytes wasm))))

(define (run-case name domain range reference certificate sample slots expected)
  (define-values (n m perm) (compile-export fixture name domain range reference certificate))
  (same! 'domain-width n (arity domain))
  (same! 'output-width m (arity range))
  (same! 'ordered-positions perm slots)
  (define nested (run-target (format "~a-nested" name)
                             (nested-program domain range perm sample) expected))
  ;; Separate positional ABI baseline; uses oracle positions, not the lowerer.
  (define flat (run-target (format "~a-flat-reference" name)
                           (flat-program n m slots sample) expected))
  (printf "~a positions ~s => ~s; nested identical to flat off/on: ~s\n"
          name perm expected (map equal? nested flat)))

(define left '(Pair Word (Pair Word Word)))
(define right '(Pair (Pair Word Word) Word))
(define nested-left '(Pair (Pair Word (Pair Null Word)) Word))
(define nested-right '(Pair Word (Pair (Pair Null Word) Word)))
(define (case! name a b sample slots expected)
  (run-case name a b
            (string->symbol (format "~a-spec" name))
            (string->symbol (format "~a-correct" name))
            sample slots expected))
(case! 'swap left right '(11 22 33) '(1 2 0) '(22 33 11))
(case! 'associate nested-left nested-right '(13 27 55) '(0 1 2) '(13 27 55))
(case! 'left-unit '(Pair Null Word) 'Word '(37) '(0) '(37))
(case! 'right-unit '(Pair Word Null) 'Word '(41) '(0) '(41))
(case! 'left-intro 'Word '(Pair Null Word) '(51) '(0) '(51))
(case! 'right-intro 'Word '(Pair Word Null) '(53) '(0) '(53))
(case! 'unit-only 'Null 'Null '() '() '())
(case! 'mutated left right '(11 22 33) '(2 1 0) '(33 22 11))

(define (reject! name predicate thunk)
  (with-handlers ([predicate (lambda (_) (printf "rejected ~a\n" name))])
    (thunk)
    (error name "unexpectedly accepted")))
(define (unsupported? e)
  (and (exn:fail? e) (regexp-match? #rx"^compile-export: unsupported " (exn-message e))))
(reject! 'stale-certificate exn:fail:pre-pie?
         (lambda ()
           (compile-export fixture 'mutated left right 'swap-spec 'swap-correct)))
(reject! 'same-slots-wrong-shape exn:fail:pre-pie?
         (lambda ()
           (compile-export fixture 'swap left left 'swap-spec 'swap-correct)))
(reject! 'opaque-zero-slot unsupported?
         (lambda ()
           (compile-export fixture 'opaque-unit 'Null 'Null 'opaque-unit 'opaque-unit-correct)))
(reject! 'forced-zero-slot unsupported?
         (lambda ()
           (compile-export fixture 'forced-unit 'Null 'Null 'forced-unit 'forced-unit-correct)))
