#lang pre-pie
(record one ([x : Word]) #:type-name One)
(define (bad [p : One]) : (= One (one (one-x p)) p)
  (refl One p))
