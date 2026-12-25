#lang pre-pie
(require "../positive.rkt")
(define (bad [x : Word]) : (= Word (sealed x) x) (refl Word x))
