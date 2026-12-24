#lang pre-pie
(: Hidden U)
(define-opaque Hidden (Pair Word Word))
(: bad (-> Hidden (Pair Word Word)))
(define (bad p) p)
