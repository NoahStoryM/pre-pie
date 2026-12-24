#lang pre-pie
(record one ([x : Word]) #:type-name One)
(: first (Π ([p : One]) Word))
(define (first q) (match q [(one x) x]))
