#lang pre-pie
(: bad (Pi ([x : Word] [y : Word]) (Id Word x y)))
(define (bad x y) (refl Word x))
