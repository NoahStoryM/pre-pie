#lang pre-pie
(define (nearest [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A y y))
  (typed-list*/shadow A a A a (= A a a) (refl A a)))
(define (repeat-fixed-null [A : U] [a : A]) : (List A A)
  (typed-list*/shadow A a A a Null null))
(define (repeat-tail [A : U] [a : A]) : (Pair A A)
  (typed-list*/shadow A a A a))
