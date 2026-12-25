#lang s-exp "../../base.rkt"
(require (for-syntax "provider.rkt"))
(define (bad [w : Word]) : Word (id w))
