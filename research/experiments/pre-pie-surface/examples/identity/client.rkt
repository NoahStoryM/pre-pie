#lang pre-pie
(require "facade.rkt")
(imports reflexivity)
(: proof (Pi ([x : Word]) (Id Word x x)))
(define (proof x) ((reflexivity) Word x))
