#lang pre-pie
(require (rename-in "macro-origin.rkt" [public imported]))
(imports imported)
(: public (-> Word (Pair Word Word)))
(define (public x) (pack x x))
(: binding-origin (Pi ([x : Word]) (Id Word (use-public x) x)))
(define (binding-origin x) (refl Word x))
