#lang s-exp "../../base.rkt"
(define (bad [x : Word]) : Word (later x))
(define (later [x : Word]) : Word x)
