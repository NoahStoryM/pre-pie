#lang pre-pie
(: a U)
(define a Word)
(match-define (list a) (ann (list Word) (List U)))
