#lang pre-pie
(require pre-pie/math/unit)
(imports unit-contract)
; Propositionally contractible does not imply judgmentally null.
(define (false-unit [p : Null]) : (= Null null p) (refl Null null))
