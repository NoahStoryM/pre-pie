#lang pre-pie
(record marked ([x : Word]) #:type-name Marked)
(: getx (Pi ([p : Marked]) Word))
(define (getx q) (match q [(marked x) x]))
