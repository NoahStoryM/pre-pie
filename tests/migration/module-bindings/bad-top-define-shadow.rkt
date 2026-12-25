#lang pre-pie
(define define : U Word)
(define (id [x : define]) : define x)
