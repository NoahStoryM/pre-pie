#lang pre-pie
(require "../api.rkt" "../selective.rkt")
(define (bad [w : Word]) : (= Word ((cell-api-read known-type-sealed-ops) ((cell-api-make known-type-sealed-ops) w)) w) (refl Word w))
