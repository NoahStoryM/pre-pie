#lang pre-pie
(require "../api.rkt" "../word.rkt")
(define (bad [w : Word]) : Word
  ((cell-api-read word-again) ((cell-api-make word-sealed) w)))
