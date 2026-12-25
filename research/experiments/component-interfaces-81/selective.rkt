#lang pre-pie
(require "api.rkt")
(provide known-type-sealed-ops known-type proof-only)
; Deliberately public carrier type Word; hide both operations and dependent law
; together as a smaller sealed record (not a fresh abstract Cell identity).
(record ops ([make : (→ Word Word)]
             [read : (→ Word Word)]
             [law : (Π ([w : Word]) (= Word (read (make w)) w))])
  #:type-name Ops)
(define-opaque hidden-ops : Ops
  (ops (λ ([w : Word]) : Word w) (λ ([w : Word]) : Word w)
       (λ ([w : Word]) : (= Word w w) (refl Word w))))
(define known-type : Type0 Word)
(define known-type-sealed-ops : (CellAPIType)
  (cell-api known-type (ops-make hidden-ops) (ops-read hidden-ops) (ops-law hidden-ops)))
; Only a proof opaque. Carrier and operations are transparent.
(define-opaque rule : (Π ([w : Word]) (= Word w w))
  (λ ([w : Word]) : (= Word w w) (refl Word w)))
(define proof-only : (CellAPIType)
  (cell-api Word (λ ([w : Word]) : Word w) (λ ([w : Word]) : Word w) rule))
