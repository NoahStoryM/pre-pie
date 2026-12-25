#lang pre-pie
(provide CellAPI cell-api cell-api-Cell cell-api-make cell-api-read cell-api-law word-api)
(define carrier : Type0 Word)
(record cell-api
 ([Cell : Type0]
  [make : (→ carrier Cell)]
  [read : (→ Cell carrier)]
  [law : (Π ([w : carrier]) (= carrier (read (make w)) w))])
 #:type-name CellAPI)
(define word-api : CellAPI
 (cell-api Word (λ (w) w) (λ (w) w) (λ (w) (refl Word w))))
