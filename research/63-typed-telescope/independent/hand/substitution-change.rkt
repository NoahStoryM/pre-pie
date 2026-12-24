#lang pre-pie
(define (abstract-first [A : U] [a : A] [c : A] [p : (= A a c)]) : (Σ ([x : A]) (= A x c))
  (ann (cons a p) (Σ ([v : A]) (= A v c))))
(define (substitute-first [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (ann (cons a (refl A a)) (Σ ([v : A]) (= A v v))))
(define (explicit-included [A : U] [a : A]) : (Σ ([x : A]) (= A x a))
  (ann (cons a (refl A a)) (Σ ([x : A]) (= A x a))))
