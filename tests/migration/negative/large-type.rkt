#lang pre-pie
(record marked ([A : Type0] [x : A]) #:type-name Marked)
(: Bad Type0)
(define Bad Marked)
