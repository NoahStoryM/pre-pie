#lang pre-pie
(define (bad [A : U] [a : A]) : A (typed-list* A a A))
