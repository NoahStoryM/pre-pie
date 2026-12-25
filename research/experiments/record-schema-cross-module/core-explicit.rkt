#lang pre-pie
(require "simple-provider.rkt")
(define (test [p : (Σ ([A : Type0] [x : A] [proof : (= A x x)]) Null)]) : (marked-A p) (marked-x p))
