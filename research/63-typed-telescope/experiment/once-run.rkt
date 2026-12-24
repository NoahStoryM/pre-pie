#lang s-exp "../base.rkt"
(require "count-macro.rkt")
(: p (Pi ([a : Word]) (Sigma ([z : Word]) (= Word z z))))
(define (p a) (typed-cons Word (once a) (= Word a a) (exactly-once (refl Word a))))
