#lang pre-pie
(define (bad [w : Word]) : (-> Word Word)
  ((λ (x y) x) w))
