#lang pre-pie
(provide Hidden)
(: Anchor U)
(define Anchor (-> Word Word))
(: Hidden U)
(define-opaque Hidden Anchor)
