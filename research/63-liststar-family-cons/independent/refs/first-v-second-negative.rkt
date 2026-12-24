#lang pre-pie
(define (bad [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A x x))
  (ann (cons a (cons a (refl A a))) (Σ ([x : A] [y : A]) (= A y y))))
