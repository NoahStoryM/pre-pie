#lang pre-pie
(require "../api.rkt" "../word.rkt")
; This is a checked law, but for a different opaque instance; cannot use it
; merely because signatures/given implementations are identical.
(define (bad [w : Word])
  : (= Word ((cell-api-read word-again) ((cell-api-make word-again) w)) w)
  ((cell-api-read-make word-sealed) w))
