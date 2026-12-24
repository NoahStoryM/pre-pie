#lang pre-pie
(define (bad [A : U] [a : A] [p : (= A a a)]) : (Pair A (= (= A a a) p p))
  (ann (cons a (refl (= A a a) p)) (Σ ([x : A]) (= (= A x x) p p))))
