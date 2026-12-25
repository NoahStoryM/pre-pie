#lang pre-pie
(require (only-in "provider.rkt" [id require]))
(define (go [x : Word]) : Word (require x))
