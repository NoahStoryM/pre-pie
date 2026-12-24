#lang pre-pie
(define (as-type [A : U] [a : A]) : (ann A U) a)
