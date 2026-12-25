#lang pre-pie
(require (for-syntax racket/base))
(define (choose [x : Word] [y : Word]) : Word x)
(define-syntax pick
  (let ([seen? #f])
    (lambda (stx)
      (when seen? (raise-syntax-error 'pick "duplicate expansion" stx))
      (set! seen? #t) (displayln "FALLBACK_ONCE")
      #'choose)))
(define (good [x : Word] [y : Word]) : (= Word x x)
  (refl Word (((pick) x) y)))
