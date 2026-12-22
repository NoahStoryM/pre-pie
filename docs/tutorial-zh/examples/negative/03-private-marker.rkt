#lang pre-pie
(: bad (Pi ([x : Word]) (Id Word x x)))
(define (bad x) #%refl)
