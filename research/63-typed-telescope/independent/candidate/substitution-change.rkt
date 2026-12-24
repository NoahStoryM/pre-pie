#lang pre-pie
(define (abstract-first [A : U] [a : A] [c : A] [p : (= A a c)]) : (Σ ([x : A]) (= A x c))
  (typed-cons A a (= A a c) p))
(define (substitute-first [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-cons A a (= A a a) (refl A a)))
(define (explicit-included [A : U] [a : A]) : (Σ ([x : A]) (= A x a))
  (ann (cons a (refl A a)) (Σ ([x : A]) (= A x a))))
