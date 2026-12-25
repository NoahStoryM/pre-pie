#lang pre-pie
(require "../provider.rkt")
(define (bad [CellAPI : Type0] [w : Word]) : CellAPI
 (make-record CellAPI Word (λ (x) x) (λ (x) x) (λ (x) (refl Word x))))
