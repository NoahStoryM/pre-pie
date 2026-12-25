#lang pre-pie
(require (for-syntax racket/base))
(define-syntax (keep stx) (syntax-case stx () [(_ x) #'x]))
(define (f [x : Word]) : Word (keep x))
