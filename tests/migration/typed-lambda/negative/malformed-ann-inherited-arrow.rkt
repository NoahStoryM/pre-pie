#lang pre-pie
(define t
  (ann (λ (w) (λ ([x : Word]) w))
       (Π ([w : Word]) (→ Word Word))))
