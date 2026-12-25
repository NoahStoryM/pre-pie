#lang pre-pie
(define id : (Π ([A : Type0] [x : A]) A) (λ (A x) x))
