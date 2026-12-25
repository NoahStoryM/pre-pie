#lang s-exp "../../base.rkt"
(require (for-syntax "source.rkt"))
(define (x [w : Word]) : Word (z w))
