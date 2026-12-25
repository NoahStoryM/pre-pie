#lang pre-pie
(require "../api.rkt")
(define (bad [s : (CellAPIType)] [t : (CellAPIType)] [c : (cell-api-Cell s)]) : (cell-api-Cell t) c)
