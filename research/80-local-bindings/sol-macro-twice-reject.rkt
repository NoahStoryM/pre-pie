#lang pre-pie
(require (for-syntax racket/base))
(define-syntax bind-once
  (let ([seen? #f])
    (lambda (stx)
      (when seen? (raise-syntax-error 'bind-once "same source form expanded twice" stx))
      (set! seen? #t)
      (syntax-case stx () [(_ x v) #'(define x v)]))))
(define F : Type0 (-> Word Word))
(define f : F (λ (w) (bind-once q w) q))
