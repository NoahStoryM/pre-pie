#lang s-exp "../base.rkt"
(: bad (Pair (-> Word Word) Word))
(define bad (typed-list* (-> Word Word) (lambda (x) x) Word (lambda (x) x)))
