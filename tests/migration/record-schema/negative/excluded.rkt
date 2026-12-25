#lang pre-pie
(require (except-in "../provider.rkt" CellAPI))
(define (bad [x : CellAPI]) : CellAPI x)
