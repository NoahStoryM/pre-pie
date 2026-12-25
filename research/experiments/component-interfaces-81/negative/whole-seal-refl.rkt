#lang pre-pie
(require "../api.rkt" "../word.rkt")
(define (bad [w : Word]) : (= Word ((cell-api-read word-sealed) ((cell-api-make word-sealed) w)) w) (refl Word w))
