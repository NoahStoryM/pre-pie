#lang pre-pie
(provide A secret id via-private)
(define-opaque A : U Word)
(define (secret [x : A]) : A x)
(define (id [x : Word]) : Word x)
(define (private [x : Word]) : Word x)
(define-syntax-rule (via-private x) (private x))
