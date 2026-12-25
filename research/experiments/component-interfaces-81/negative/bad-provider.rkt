#lang pre-pie
(require "../api.rkt")
(provide good)
(define good : (CellAPIType)
  (cell-api Word (λ ([w : Word]) : Word w) (λ ([w : Word]) : Word w)
    (λ ([w : Word]) : (= Word w w) (refl Word w))))
; This unexported, incorrect law is still checked by complete provider unit G1.
(define-opaque impossible : (Π ([a : Word] [b : Word]) (= Word a b))
  (λ ([a : Word] [b : Word]) : (= Word a b) (refl Word a)))
