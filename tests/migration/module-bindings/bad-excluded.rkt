#lang pre-pie
(require (except-in "provider.rkt" id))
(define (go [x : Word]) : Word (id x))
