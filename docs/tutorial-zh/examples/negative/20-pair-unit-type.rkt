#lang pre-pie
(require pre-pie/math/products)
; A checked mathematical isomorphism is not definitional type equality.
(define (false-unit [x : Word]) : (Pair Word Null) x)
