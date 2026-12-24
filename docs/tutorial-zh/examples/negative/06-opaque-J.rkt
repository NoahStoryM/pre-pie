#lang pre-pie
(: hidden (Pi ([x : Word]) (= Word x x)))
(define-opaque hidden (refl Word))
(: bad (Pi ([x : Word]) (= Word (J (hidden x) (y q Word) x) x)))
(define (bad x) (refl Word x))
