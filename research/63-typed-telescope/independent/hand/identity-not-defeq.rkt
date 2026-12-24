#lang pre-pie
(: a Null)
(define a null)
(: c Null)
(define c a)
(: separate (Σ ([x : Null]) (= Null x c)))
(define separate (ann (cons a (refl Null c)) (Σ ([v : Null]) (= Null v c))))
