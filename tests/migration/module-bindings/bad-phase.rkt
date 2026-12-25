#lang pre-pie
(require (for-syntax "provider.rkt"))
(define (f [x : Word]) : Word (id x))
