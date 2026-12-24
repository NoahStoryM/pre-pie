#lang pre-pie
(: eta (Pi ([u : Null]) (Id Null null u)))
(define (eta u) (refl Null null))
