#lang pre-pie
(require "provider.rkt")
(provide seal Cell create read law)
(define inside : CellAPI
 (cell-api (Pair Word Null)
  (λ (w) (pack w null)) (λ (p) (car Word Null p)) (λ (w) (refl Word w))))
(define-opaque seal : CellAPI inside)
(define Cell : Type0 (cell-api-Cell seal))
(define create : (→ Word Cell) (cell-api-make seal))
(define read : (→ Cell Word) (cell-api-read seal))
(define law : (Π ([w : Word]) (= Word (read (create w)) w)) (cell-api-law seal))
