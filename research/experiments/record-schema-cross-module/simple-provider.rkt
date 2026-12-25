#lang pre-pie
(provide Marked marked marked-A marked-x marked-proof)
(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)
