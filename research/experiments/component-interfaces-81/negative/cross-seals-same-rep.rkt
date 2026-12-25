#lang pre-pie
(require "../api.rkt" "../word.rkt")
(define (bad [c : (cell-api-Cell word-sealed)]) : (cell-api-Cell word-again) c)
