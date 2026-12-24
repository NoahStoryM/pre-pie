#lang s-exp "../base.rkt"
(: bad (List (-> Word Word) Word Null))
(define bad (typed-list (-> Word Word) (lambda (x) x) Word U Null null))
