#lang pre-pie
(require "../sealed.rkt")
(define (bad [w : Word]) : published-cell (pack w null))
