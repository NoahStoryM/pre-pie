#lang pre-pie
(define (bad [A : U] [a : A]) : U
  (car (typed-cons U A A a)))
(define (beta [A : U] [a : A]) : (= A (car (typed-cons A a (= A a a) (refl A a))) a)
  (refl A a))
(define (dep-tail [A : U] [a : A]) : (= A a a)
  (car (cdr (typed-list A a (= A a a) (refl A a)))))
