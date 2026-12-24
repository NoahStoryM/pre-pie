#lang pre-pie
(: bad (Pi ([p : Null]) (= Null null p)))
(define (bad p) (refl Null null))
