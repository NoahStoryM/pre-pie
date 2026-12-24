#lang pre-pie
(record One ([x : Word]))
(: bad (Record One))
(define bad (make-record One))
