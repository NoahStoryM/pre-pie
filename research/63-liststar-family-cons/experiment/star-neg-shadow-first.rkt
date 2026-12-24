#lang s-exp "../base.rkt"
(: bad (Pi ([a : Word]) (Σ ([x : Word] [y : Word]) (= Word x x))))
(define (bad a) (typed-list*/shadow Word a Word a (= Word a a) (refl Word a)))
