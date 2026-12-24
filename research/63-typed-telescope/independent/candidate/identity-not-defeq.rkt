#lang pre-pie
(: a Null)
(define a null)
(: c Null)
(define c a)
(: separate (Σ ([x : Null]) (= Null x c)))
(define separate (typed-cons Null a (= Null a c) (refl Null c)))
