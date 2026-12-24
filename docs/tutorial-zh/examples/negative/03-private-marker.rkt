#lang pre-pie
(: bad (Pi ([x : Word]) (= Word x x)))
(define (bad x) #%refl)
