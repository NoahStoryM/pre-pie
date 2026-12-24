#lang pre-pie
(: Hidden U)
(define-opaque Hidden Word)
(: bad (-> Hidden Word))
(define (bad x) x)
