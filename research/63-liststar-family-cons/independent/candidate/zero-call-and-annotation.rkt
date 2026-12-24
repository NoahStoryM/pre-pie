#lang pre-pie
(define-syntax-rule (annexpr A a) (ann a A))
(define (zero-call [A : U] [a : A]) : (Pair A (= A a a))
  (typed-list* A (a) (= A a a) (refl A a)))
(define (ann-macro [A : U] [a : A]) : (Pair A (= A a a))
  (typed-list* A (annexpr A a) (= A a a) (refl A a)))
