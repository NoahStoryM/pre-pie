#lang s-exp "../base.rkt"
(: bad (Pi ([A : U] [a : A] [f : (-> A A)]) (Σ ([x : A]) (= A x x))))
(define (bad A a f) (typed-cons A (f a) (= A (f a) (f a)) (refl A (f a))))
