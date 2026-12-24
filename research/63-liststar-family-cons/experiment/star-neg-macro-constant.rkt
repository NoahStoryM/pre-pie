#lang s-exp "../base.rkt"
(define-syntax-rule (as-name a) a)
(: bad (Pi ([a : Word]) (Pair Word (= Word a a))))
(define (bad a) (typed-list* Word (as-name a) (= Word a a) (refl Word a)))
