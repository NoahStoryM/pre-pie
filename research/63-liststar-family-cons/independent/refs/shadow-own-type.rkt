#lang pre-pie
(: anchor Null)
(define anchor null)
(define (T [u : Null]) : U (J (cdr u) (f p U) Null))
(: exact (Σ ([x : Null] [y : (T x)]) Null))
(define exact (ann (cons anchor (cons anchor null)) (Σ ([first : Null] [second : (T first)]) Null)))
