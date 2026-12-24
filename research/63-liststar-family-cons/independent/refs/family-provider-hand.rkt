#lang pre-pie
(provide family-cons pair-cons)
(define (family-cons [A : U] [a : A] [F : (-> A U)] [b : (F a)]) : (Σ ([x : A]) (F x))
  (cons a b))
(define (pair-cons [A : U] [a : A] [B : U] [b : B]) : (Pair A B)
  (family-cons A a (lambda (x) B) b))
