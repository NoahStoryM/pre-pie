#lang pre-pie
; ann is a valid term form, but a bare top-level definition currently
; has no standalone synthesis entry in the prototype.
(define identity (ann (lambda (x) x) (-> Word Word)))
