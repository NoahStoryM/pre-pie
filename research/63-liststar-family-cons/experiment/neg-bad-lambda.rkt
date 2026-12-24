#lang s-exp "../base.rkt"
(: bad (Pair Word Word))
(define bad (typed-cons Word (lambda (x) x) Word (lambda (y) y)))
