#lang s-exp "../base.rkt"
(: bad (Pi ([A : U] [a : A] [b : A]) (Σ ([x : A]) (= A x x))))
(define (bad A a b) (typed-list* A a (= A a a) (refl A b)))
