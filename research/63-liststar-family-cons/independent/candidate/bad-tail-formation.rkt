#lang pre-pie
(define (bad [A : U] [a : A] [p : (= A a a)]) : (Pair A (= (= A a a) p p))
  (typed-list* A a (= (= A a a) p p) (refl (= A a a) p)))
