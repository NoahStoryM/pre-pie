#lang s-exp "../base.rkt"
(: make (Pi ([a : Word] [c : Word] [p : (= Word a c)]) (Σ ([x : Word]) (= Word x c))))
(define (make a c p) (typed-cons Word a (= Word a c) p))
(: bad (Pi ([a : Word]) (Σ ([x : Word]) (= Word x x))))
(define (bad a) (make a a (refl Word a)))
