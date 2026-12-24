#lang s-exp "../base.rkt"
(: bad (Pair Word Null))
(define bad (typed-list* Word U Null null))
