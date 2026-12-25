#lang pre-pie
(: Public Type0)
(define-opaque Public Word)
(: seal (-> Public Public))
(define (seal x) x)
(provide Public seal)
