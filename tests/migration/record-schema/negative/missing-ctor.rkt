#lang pre-pie
(require (only-in "../provider.rkt" CellAPI word-api))
(define (bad [w : Word]) : Word (match word-api [(cell-api T m r p) (r (m w))]))
