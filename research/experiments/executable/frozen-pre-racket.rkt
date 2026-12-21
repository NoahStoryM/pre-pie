#lang racket/base
;; Hand-written Boolean representation of exactly the two fixture inputs.
;; Run against research/v0.5-reference, not with a production change.
(require racket/cmdline racket/file racket/system
         pre-racket pre-racket/eval)

(define (check-equal? actual expected)
  (unless (equal? actual expected)
    (error 'classifier-check "expected ~s, got ~s" expected actual)))
(define (check-true p)
  (unless p (error 'classifier-check "expected a matching wasm export result")))

(define out (command-line #:args (out) out))
(make-directory* out)
(define (source certified?)
  (map (lambda (d) (datum->syntax #f d))
       (list
        (list ': 'flip-tag
              (if certified?
                  '(Π ([input : Boolean])
                     (Refine ([result : i32]) (i32= result (if input 0 1))))
                  '(→ Boolean i32)))
        '(define (flip-tag x) (if x 0 1))
        '(: left-case (→ i32))
        '(define (left-case) (flip-tag #f))
        '(: right-case (→ i32))
        '(define (right-case) (flip-tag #t))
        '(provide left-case right-case))))

(define prefix (or (find-executable-path "wat2wasm") (error 'runner "missing wat2wasm")))
(define validator (or (find-executable-path "wasm-validate") (error 'runner "missing wasm-validate")))
(define runner (or (find-executable-path "wasm-interp") (error 'runner "missing wasm-interp")))
(define (write-wasm stem wat)
  (define w (build-path out (string-append stem ".wat")))
  (define b (build-path out (string-append stem ".wasm")))
  (display-to-file wat w #:exists 'truncate/replace)
  (unless (system* prefix w "-o" b) (error 'runner "assembly failed: ~a" stem))
  (unless (system* validator b) (error 'runner "validation failed: ~a" stem))
  b)

(for ([certificate? '(#f #t)])
  (define c (compile-pre-racket-checked (source certificate?) #:tier 'base))
  (check-equal? (eval-pre-racket-export c 'left-case) (eval-ok '(1)))
  (check-equal? (eval-pre-racket-export c 'right-case) (eval-ok '(0)))
  (printf "Path A certificate=~a: (1 0)\n" certificate?))

(for ([opt? '(#f #t)])
  (define bare (compile-pre-racket (source #f) #:tier 'base #:opt? opt?))
  (define certified (compile-pre-racket (source #t) #:tier 'base #:opt? opt?))
  (check-equal? bare certified)
  (define suffix (if opt? "-opt" "-unopt"))
  (define b0 (write-wasm (string-append "bare" suffix) bare))
  (define b1 (write-wasm (string-append "certified" suffix) certified))
  (check-equal? (file->bytes b0) (file->bytes b1))
  (printf "WAT and Wasm identical at opt=~a\n" opt?)
  (define result (open-output-string))
  (unless (parameterize ([current-output-port result]) (system* runner b1 "--run-all-exports"))
    (error 'runner "execution failed"))
  (define lines (get-output-string result))
  (check-true (regexp-match? #rx"left-case\\(\\) => i32:1" lines))
  (check-true (regexp-match? #rx"right-case\\(\\) => i32:0" lines))
  (display lines))
