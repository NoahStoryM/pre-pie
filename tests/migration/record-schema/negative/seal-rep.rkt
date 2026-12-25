#lang pre-pie
(require "../sealed.rkt")
(define (bad [w : Word]) : Cell (pack w null))
