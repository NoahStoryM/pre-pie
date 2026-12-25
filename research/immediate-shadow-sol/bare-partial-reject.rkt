#lang pre-pie
(define (bad [w : Word]) : (-> Word Word)
 ((λ (x) (λ (x) x)) w))
