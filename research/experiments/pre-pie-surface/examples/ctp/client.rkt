#lang pre-pie
(require (rename-in "endomorphisms.rkt" [alpha diagonal]))
(imports E EArr diagonal dupE)
(: example
   (Pi ([x : Word] [y : Word])
     (Id E ((diagonal dupE) (pack x y)) (pack x x))))
(define (example x y) (refl E (pack x x)))
