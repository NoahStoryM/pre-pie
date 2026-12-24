#lang pre-pie
(record marked ([A : U] [x : A]) #:type-name Marked)
(: Bad U)
(define Bad Marked)
