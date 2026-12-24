#lang pre-pie
(define (as-type [A : U] [a : A]) : (typed-list* U A) a)
