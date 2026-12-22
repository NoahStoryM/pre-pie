#lang pre-pie
(: hidden (Pi ([x : Word]) (Id Word x x)))
(define-opaque hidden (refl Word))
(: bad (Pi ([x : Word]) (Id Word (J (hidden x) (y q Word) x) x)))
(define (bad x) (refl Word x))
