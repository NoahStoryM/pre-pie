#lang pre-pie
(record Two ([x : Word] [y : Word]))
(: bad (-> (Record Two) Word))
(define (bad p) (with-record Two p ([x a] [x b]) a))
