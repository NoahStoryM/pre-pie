#lang pre-pie
(record Marked ([A : U] [x : A] [p : (Id A x x)]))
(: Impossible U)
(define Impossible (Record Marked))
