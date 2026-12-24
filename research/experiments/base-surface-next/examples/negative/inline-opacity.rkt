#lang pre-pie
(define-opaque (hidden [x : Word]) : Word x)
(: impossible (Pi ([x : Word]) (= Word (hidden x) x)))
(define (impossible x) (refl Word x))
