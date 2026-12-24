#lang s-exp "../base.rkt"
(require "family.rkt")
(imports family-cons)
(: bad (Σ ([T : U]) U))
(define bad (family-cons U Word (lambda (T) U) Word))
