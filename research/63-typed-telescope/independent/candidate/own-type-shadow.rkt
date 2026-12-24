#lang pre-pie
(: A U)
(define A Null)
(: x A)
(define x null)
; The first value x is not in scope in own type, independently check type even if b accepted.
(: yes (Σ ([z : A]) (= A z z)))
(define yes (typed-cons A x (= A x x) (refl A x)))
; Global type names selected for dependent fields do not bind their own types.
(define (use [A : U] [a : A]) : (Σ ([X : U] [x : X]) (Pair (= X x x) Null))
  (typed-list U A A a (= A a a) (refl A a)))
(define (own-ref [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-cons ((ann (lambda (z) A) (-> A U)) a) a (= A a a) (refl A a)))
