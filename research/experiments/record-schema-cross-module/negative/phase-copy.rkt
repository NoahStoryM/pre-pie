#lang pre-pie
(require "phase-type-provider.rkt")
(define (bad [x : fake]) : fake x)
