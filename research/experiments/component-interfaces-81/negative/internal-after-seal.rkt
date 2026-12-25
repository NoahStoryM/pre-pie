#lang pre-pie
(require "../api.rkt")
(define private : (CellAPIType)
  (cell-api Word (λ ([w : Word]) : Word w) (λ ([w : Word]) : Word w)
    (λ ([w : Word]) : (= Word w w) (refl Word w))))
(define-opaque sealed : (CellAPIType) private)
; Current opacity is in the defining module too, not merely on export.
(define (bad [w : Word]) : (cell-api-Cell sealed) w)
