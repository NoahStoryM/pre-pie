#lang pre-pie
(require (for-syntax "../provider.rkt"))
(define (bad [x : CellAPI]) : CellAPI x)
