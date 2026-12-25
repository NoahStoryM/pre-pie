#lang pre-pie
(require "../provider.rkt")
(define (bad [fixed : Word]) : CellAPI
 (cell-api Word (λ (w) fixed) (λ (w) w) (λ (w) (refl Word w))))
