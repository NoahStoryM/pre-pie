#lang pre-pie
(require (for-syntax racket/base))
(define-syntax (two-once stx)
 (syntax-case stx () [(_ w) (begin (displayln "ONCE") #'(λ ([T : Type0] [U : Type0]) : U w))]))
(define (bad [w : Word]) : Word (((two-once w) Word) Word))
