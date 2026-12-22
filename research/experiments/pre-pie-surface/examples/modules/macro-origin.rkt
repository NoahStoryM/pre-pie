#lang pre-pie
(provide public use-public)
(: public (-> Word Word))
(define (public x) x)
(define-syntax-rule (use-public x) (public x))
