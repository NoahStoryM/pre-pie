#lang pre-pie
(require "../api.rkt")
(define bad : (CellAPIType) (cell-api Word (λ ([w : Word]) : Word w) (λ ([w : Word]) : Word w)))
