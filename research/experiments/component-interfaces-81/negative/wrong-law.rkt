#lang pre-pie
(require "../api.rkt")
(define (bad [x : Word]) : (CellAPIType) (cell-api Word (λ ([w : Word]) : Word x) (λ ([w : Word]) : Word w) (λ ([w : Word]) : (= Word w w) (refl Word w))))
