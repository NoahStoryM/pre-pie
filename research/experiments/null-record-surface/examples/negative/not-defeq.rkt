#lang pre-pie
(record One ([x : Word]))
(: bad (-> (Record One) Word))
(define (bad p) p)
