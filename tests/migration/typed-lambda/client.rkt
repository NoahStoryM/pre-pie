#lang pre-pie
(require (rename-in "positive.rkt" [id-typed id-imported]))
(define (law [x : Word]) : (= Word (id-imported Word x) (id-separate Word x))
  (refl Word (id-ann Word x)))
(define (apply-sealed [x : Word]) : Word (sealed x))
