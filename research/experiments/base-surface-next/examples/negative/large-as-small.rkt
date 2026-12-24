#lang pre-pie
(record marked ([A : U] [x : A]) #:type-name Marked)
(: bad U)
(define bad Marked)
