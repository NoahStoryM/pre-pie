#lang s-exp "../base.rkt"
(require "count-macro.rkt")
(: p (Pi ([a : Word]) (Pair Word Word)))
(define (p a) (typed-list* Word (once a) Word (exactly-once a)))
