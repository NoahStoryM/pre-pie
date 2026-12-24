#lang s-exp "../base.rkt"
(: bad (Pi ([A : U] [a : A]) (Pair A U)))
(define (bad A a) (typed-cons a a U A))
