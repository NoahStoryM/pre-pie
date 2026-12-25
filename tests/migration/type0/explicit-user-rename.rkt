#lang pre-pie
(require (only-in pre-pie/base [Type0 U]))
(define (id [A : U] [x : A]) : A x)
