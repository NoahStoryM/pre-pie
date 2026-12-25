#lang pre-pie
(require "../provider.rkt")
(define (bad [w : Word]) : Word (match w [(cell-api T m r p) w]))
