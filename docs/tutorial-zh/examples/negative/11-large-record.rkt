#lang pre-pie
(record marked ([A : Type0] [x : A]) #:type-name Marked)
(: bad Type0)
(define bad Marked)
