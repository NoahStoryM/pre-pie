#lang s-exp "../base.rkt"
(: bad (Pi ([A : U] [a : A] [p : (= A a a)]) (Pair A (= (= A a a) p p))))
(define (bad A a p) (typed-list* A a (= (= A a a) p p) (refl (= A a a) p)))
