#lang pre-pie
(require "../api.rkt" (prefix-in a: "../origin-a.rkt") (prefix-in b: "../origin-b.rkt"))
(define (bad [c : (cell-api-Cell a:seal)]) : (cell-api-Cell b:seal) c)
