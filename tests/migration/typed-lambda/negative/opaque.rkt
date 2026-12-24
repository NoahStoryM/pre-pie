#lang pre-pie
(require "../positive.rkt")
(imports sealed)
(define (bad [x : Word]) : (= Word (sealed x) x) (refl Word x))
