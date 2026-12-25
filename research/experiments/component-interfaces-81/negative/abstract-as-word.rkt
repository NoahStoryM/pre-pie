#lang pre-pie
(require "../api.rkt")
(define (bad [s : (CellAPIType)] [w : Word]) : (cell-api-Cell s) w)
