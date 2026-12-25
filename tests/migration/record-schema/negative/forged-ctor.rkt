#lang pre-pie
(require "forgery-host.rkt" "../provider.rkt")
(define (bad [w : Word]) : Word (match word-api [(fake T m r p) w]))
