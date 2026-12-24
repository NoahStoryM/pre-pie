#lang pre-pie
(: id (Π ([A : U] [x : A]) A))
(define (id A x) x)
(define (id-inline [A : U] [x : A]) : A x)
