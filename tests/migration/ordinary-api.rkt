#lang racket/base
(require racket/port racket/list rackunit
         "../../elaborator.rkt" "../../kernel.rkt"
         (only-in "../../main.rkt" exn:fail:pre-pie? exn:fail:budget?))
(define args (current-command-line-arguments))
(unless (= (vector-length args) 1) (error 'usage "ordinary source file"))
(define (read-forms in)
  (port-count-lines! in)
  (port->list (lambda (p) (read-syntax 'migration-fixture p)) in))
(define forms (call-with-input-file (vector-ref args 0) read-forms))
(define (string-forms s) (read-forms (open-input-string s)))
(define checked (check-source forms #:budget 100000000))
(check-true (source-checked? checked))
(check-false (verified? checked))
(check-true (> (length (source-checked-declarations checked)) 0))
(define verified (verify-source checked #:producer-budget 100000000
                                #:verification-budget 100000000 #:comparison-budget 100000000))
(check-true (verified? verified))
(check-false (source-checked? verified))
(check-exn exn:fail:pre-pie?
           (lambda () (check-source (string-forms "(: bad Word) (define bad (ann Word Word))"))))
(check-exn exn:fail:pre-pie?
           (lambda () (check-source (string-forms "(: bad U) (define bad U)"))))
(check-exn exn:fail:budget? (lambda () (check-source forms #:budget 0)))
(check-exn exn:fail:evidence-budget? (lambda () (verify-source checked #:producer-budget 0
          #:verification-budget 100000000 #:comparison-budget 100000000)))
(check-exn exn:fail:budget? (lambda () (verify-source checked #:producer-budget 100000000
          #:verification-budget 0 #:comparison-budget 100000000)))
(check-exn exn:fail:budget? (lambda () (verify-source checked #:producer-budget 100000000
          #:verification-budget 100000000 #:comparison-budget 0)))
;; Budget failure must not poison later verification of exactly the same checked handle.
(check-true (verified? (verify-source checked #:producer-budget 100000000
                                      #:verification-budget 100000000 #:comparison-budget 100000000)))
(displayln "PASS source-only/independent verified distinction; original annotation negative; explicit budget no-judgment and recovery")
