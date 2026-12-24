#lang pre-pie
(define (two [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-list* A a (= A a a) (refl A a)))
(define (fixed-null [A : U] [a : A]) : (Σ ([x : A]) (Pair (= A x x) Null))
  (typed-list* A a (= A a a) (refl A a) Null null))
(define (same [A : U] [a : A]) : (Pair A A)
  (typed-list* A a A a))
