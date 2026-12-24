#lang s-exp "../base.rkt"
(require "family.rkt")
(imports family-cons)
(: bad (Pi ([a : Word]) (Σ ([x : Word] [T : U]) T)))
(define (bad a) (family-cons Word a (lambda (x) (Σ ([T : U]) T)) (typed-list* U Word Word a)))
