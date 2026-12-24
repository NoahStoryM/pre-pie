#lang pre-pie
(define (nearest [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A y y))
  (ann (cons a (cons a (refl A a))) (Σ ([first : A] [second : A]) (= A second second))))
(define (repeat-fixed-null [A : U] [a : A]) : (List A A)
  (ann (cons a (cons a null)) (Σ ([x : A] [y : A]) Null)))
(define (repeat-tail [A : U] [a : A]) : (Pair A A)
  (ann (cons a a) (Σ ([x : A]) A)))
