#lang pre-pie
(require "../provider.rkt")
(define (bad [cell-api : Type0] [w : Word]) : Word
 (match word-api [(cell-api T m r p) (r (m w))]))
