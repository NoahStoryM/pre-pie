#lang pre-pie
(require "../provider.rkt")
(define bad : CellAPI (make-record/named CellAPI [Cell Word] [make (λ (w) w)] [read (λ (w) w)]))
