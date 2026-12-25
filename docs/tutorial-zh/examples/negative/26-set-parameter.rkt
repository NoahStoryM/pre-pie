#lang pre-pie
(define (f [a : Word]) : Word (set! a a) a)
