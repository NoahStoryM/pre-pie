#lang pre-pie
(require "../parametric-large.rkt" "../api.rkt" "../selective.rkt")
(define (bad [w : Word])
  : (= Word (J ((cell-api-read-make proof-only) w) (y q Word) w) w)
  (refl Word w))
