#lang s-exp "../../base.rkt"
(require (only-in racket/base add1))
(define (bad [x : Word]) : Word (add1 x))
