#lang pre-pie
(require "../api.rkt")
(define (bad [s : (CellAPIType)] [w : Word]) : Word (match s [(cell-api C mk rd law) (rd (mk w))]))
