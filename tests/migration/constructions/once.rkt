#lang pre-pie
(require "count-macro.rkt")
(: p (Pi ([a : Word]) (Sigma ([z : Word]) (= Word z z))))
(define (p a) (list* Word (once a) (= Word a a) (exactly-once (refl Word a))))
