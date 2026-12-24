#lang s-exp "../base.rkt"
(: bad (Pi ([a : Word]) (List Word Word)))
(define (bad a) (typed-list Word a Word a))
