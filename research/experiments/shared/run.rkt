#lang racket/base
(require racket/cmdline racket/file racket/match racket/port racket/runtime-path racket/system
         (prefix-in pp: "../../../main.rkt")
         pre-racket pre-racket/eval
         "lower.rkt")

(define-runtime-path original "../executable/classifier.pp")
(define-runtime-path suffix "variants.pp")
(define out (command-line #:args (out) out))
(make-directory* out)
(define combined (build-path out "checking-unit.pp"))
(call-with-output-file combined #:exists 'truncate/replace
  (lambda (port)
    (display (file->string original) port)
    (newline port)
    (display (file->string suffix) port)))

(define (same! label actual expected)
  (unless (equal? actual expected)
    (error label "expected ~s, got ~s" expected actual)))
(define (must-reject label predicate thunk)
  (with-handlers ([predicate (lambda (_) (printf "rejected ~a\n" label))])
    (thunk)
    (error label "unexpected successful export")))
(define (unsupported? e)
  (and (exn:fail? e)
       (regexp-match? #rx"^lower-export: unsupported retained residual:" (exn-message e))))
(define (tool name)
  (or (find-executable-path name) (error 'replay "tool missing: ~a" name)))
(define wat2wasm (tool "wat2wasm"))
(define validate (tool "wasm-validate"))
(define interp (tool "wasm-interp"))
(define (run-tool command . args)
  (unless (apply system* command args)
    (error 'replay "tool failed: ~a" command)))

;; The emitted export accepts Boolean. Only the i32-result wrapper functions
;; are exposed to WABT: no noncanonical machine bit enters this experiment.
(define (forms body)
  (list '(: choose-tag (→ Boolean i32))
        (list 'define '(choose-tag bit) body)
        '(: left-case (→ i32))
        '(define (left-case) (choose-tag #f))
        '(: right-case (→ i32))
        '(define (right-case) (choose-tag #t))
        '(provide left-case right-case)))
(define (as-syntax datums) (map (lambda (d) (datum->syntax #f d)) datums))
(define (source! p entry values)
  (for ([x '(input0 input1)] [v values])
    (define normal (pp:normal-expression p (list entry x) '(-> Word Word Word)))
    (define represented
      (match normal
        [(list 'lambda (list a) (list 'lambda (list b) c))
         (cond [(eq? c a) 0] [(eq? c b) 1]
               [else (error 'source "not a represented value")])]
        [_ (error 'source "not a represented value")]))
    (same! 'source represented v)))

(define (target! stem datums values)
  (define source (build-path out (string-append stem ".rkt")))
  (call-with-output-file source #:exists 'truncate/replace
    (lambda (port)
      (displayln "#lang pre-racket/base" port)
      (for ([d datums]) (write d port) (newline port))))
  (define checked (compile-pre-racket-checked (as-syntax datums) #:tier 'base))
  (for ([name '(left-case right-case)] [v values])
    (same! 'path-a (eval-pre-racket-export checked name) (eval-ok (list v))))
  (for ([opt? '(#f #t)])
    (define basename (string-append stem (if opt? "-opt" "-unopt")))
    (define text (compile-pre-racket (as-syntax datums) #:tier 'base #:opt? opt?))
    (define wat (build-path out (string-append basename ".wat")))
    (define wasm (build-path out (string-append basename ".wasm")))
    (display-to-file text wat #:exists 'truncate/replace)
    (run-tool wat2wasm wat "-o" wasm)
    (run-tool validate wasm)
    (define observed (open-output-string))
    (parameterize ([current-output-port observed]) (run-tool interp wasm "--run-all-exports"))
    (same! 'wasm (string->bytes/utf-8 (get-output-string observed))
           (string->bytes/utf-8
            (format "left-case() => i32:~a\nright-case() => i32:~a\n"
                    (car values) (cadr values)))))
  (printf "~a Path A + Wasm off/on: ~s\n" stem values))

(define p (pp:read-program-file combined))
(define generated (lower-export original 'classify 'Spec 'correct))
(define mutation (lower-export combined 'mutated 'MutExact 'mutated-ok))
(when (equal? generated mutation) (error 'mutation "changed source did not change target"))
(printf "source-generated bodies: ~s ; ~s\n" generated mutation)
(source! p 'classify '(1 0))
(source! p 'mutated '(0 1))
(target! "generated" (forms generated) '(1 0))
(target! "mutation" (forms mutation) '(0 1))
;; Hand-written reference, independent of the selector lowering grammar.
(target! "handwritten" (forms '(i32- 1 (if bit 1 0))) '(1 0))

(must-reject 'stale-certificate pp:exn:fail:pre-pie?
             (lambda () (lower-export combined 'mutated 'Spec 'correct)))
(must-reject 'wrong-carrier pp:exn:fail:pre-pie?
             (lambda () (lower-export original 'neutral-0 'Spec 'correct)))
(must-reject 'retained-J unsupported?
             (lambda () (lower-export combined 'blocked-J 'Spec 'blocked-J-ok)))
(must-reject 'retained-rec unsupported?
             (lambda () (lower-export combined 'blocked-rec 'Spec 'blocked-rec-ok)))
