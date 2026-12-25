#lang pre-pie
(require (only-in "bad-provider.rkt" Broken))
(define (good [w : Word]) : Word w)
