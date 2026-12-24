#lang pre-pie
(require (rename-in "family-provider-hand.rkt" [family-cons make-it] [pair-cons plain]))
(imports make-it plain)
(define (renamed [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (make-it A a (lambda (x) (= A x x)) (refl A a)))
(define (pair [A : U] [a : A] [B : U] [b : B]) : (Pair A B)
  (((plain A) a) B b))
