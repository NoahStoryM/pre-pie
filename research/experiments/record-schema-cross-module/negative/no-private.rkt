#lang pre-pie
(require "../nested-provider.rkt")
(define (bad [x : Inner]) : Inner x)
