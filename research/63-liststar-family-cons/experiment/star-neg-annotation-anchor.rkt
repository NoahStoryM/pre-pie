#lang s-exp "../base.rkt"
(: bad (Pi ([a : Word]) (Σ ([x : Word]) (= Word x x))))
(define (bad a) (typed-list* Word (ann a Word) (= Word a a) (refl Word a)))
