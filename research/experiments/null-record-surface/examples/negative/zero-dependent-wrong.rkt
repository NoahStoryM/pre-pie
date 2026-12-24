#lang pre-pie
(record Empty ())
(: zero-dependent (Pi ([p : (Record Empty)]) (Id Null p p)))
(define (zero-dependent p) (with-record Empty p () (refl Null null)))
