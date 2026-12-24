#lang s-exp "../base.rkt"
(require "family.rkt")
(imports family-cons)
(: bad (Pi ([a : Word] [b : Word]) (Σ ([x : Word]) (= Word x x))))
(define (bad a b) (family-cons Word a (lambda (x) (= Word x x)) (refl Word b)))
