#lang pre-pie
(require (only-in pre-pie/base [typed-cons make-bound] [typed-list make-list]))
(define (dep [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (make-bound A a (= A a a) (refl A a)))
(define (one [A : U] [a : A]) : (Pair A Null) (make-list A a))
