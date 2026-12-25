#lang pre-pie
(require (only-in "provider.rkt" CellAPI))
(define (identity [v : CellAPI]) : CellAPI v)
(define constructed : CellAPI
 (make-record/named CellAPI
   [law (λ (w) (refl Word w))] [read (λ (w) w)] [Cell Word] [make (λ (w) w)]))
(define (view [v : CellAPI] [w : Word]) : Word
 (with-record CellAPI v ([read r] [make m] [law p] [Cell T]) (r (m w))))
