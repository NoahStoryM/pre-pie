#lang pre-pie
(require "../sealed.rkt")
(define (bad [w : Word]) : (Pair Word Null) (inside-make w))
