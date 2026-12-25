#lang pre-pie
(require "../api.rkt" "../word.rkt" "../pair.rkt")
(define (bad [c : (cell-api-Cell word-api)]) : (cell-api-Cell pair-api) c)
