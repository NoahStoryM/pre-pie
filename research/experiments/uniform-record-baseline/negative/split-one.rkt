#lang pre-pie
(record One ([x : Word]))
(: first (-> (Record One) Word))
(define (first p) (split-record One p ([x x]) (q Word) x))
