#lang pre-pie
(require "../api.rkt")
; Even before fulfilling laws, signature member type must match its declaration.
(define bad : (CellAPIType)
  (cell-api (Pair Word Null) (λ ([w : Word]) : Word w)
    (λ ([p : (Pair Word Null)]) : Word (car Word Null p))
    (λ ([w : Word]) : (= Word w w) (refl Word w))))
