#lang pre-pie
(: Public U)
(define-opaque Public Word)
(: seal (-> Public Public))
(define (seal x) x)
(provide Public seal)
