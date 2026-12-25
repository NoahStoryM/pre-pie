#lang pre-pie
(require "../api.rkt" "../word.rkt" "../pair.rkt")
(define (bad [c : (cell-api-Cell word-sealed)]) : (cell-api-Cell pair-sealed) c)
