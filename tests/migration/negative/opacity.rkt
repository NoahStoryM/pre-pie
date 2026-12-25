#lang pre-pie
(: Hidden Type0)
(define-opaque Hidden Word)
(: bad (-> Hidden Word))
(define (bad x) x)
