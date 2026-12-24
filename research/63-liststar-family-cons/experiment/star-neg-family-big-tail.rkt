#lang s-exp "../base.rkt"
(require "family.rkt")
(imports family-cons)
(: bad (Pi ([a : Word]) (Σ ([x : Word]) U)))
(define (bad a) (family-cons Word a (lambda (x) U) Word))
