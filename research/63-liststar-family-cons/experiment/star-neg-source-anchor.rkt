#lang s-exp "../base.rkt"
(define-syntax-rule (as-name a) a)
(: bad (Pi ([a : Word]) (Σ ([x : Word]) (= Word x x))))
(define (bad a) (typed-list*/source Word (as-name a) (= Word a a) (refl Word a)))
