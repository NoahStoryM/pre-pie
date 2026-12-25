#lang pre-pie
(require "../provider.rkt")
(define (bad [w : Word]) : Word (match word-api [(cell-api T m r) w]))
