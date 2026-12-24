#lang s-exp "../base.rkt"
(require "count-macro.rkt")
(: p (Pi ([a : Word]) (Pair Word (= Word a a))))
(define (p a) (typed-list*/source Word (once a) (= Word a a) (exactly-once (refl Word a))))
