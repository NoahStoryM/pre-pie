#lang pre-pie
(require (only-in "bad-provider.rkt" Broken))
(define (identity [x : Broken]) : Broken x)
