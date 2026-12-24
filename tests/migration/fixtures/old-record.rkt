#lang pre-pie
(record One ([x : Word]))
(: build (-> Word (Record One)))
(define (build w) (make-record/named One [x w]))
(: observe (-> (Record One) Word))
(define (observe p) (get One p x))
