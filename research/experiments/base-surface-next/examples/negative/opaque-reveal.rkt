#lang pre-pie
(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)
(: sealed Marked)
(define-opaque sealed (marked (-> Word Word) (lambda (w) w)
                              (refl (-> Word Word) (lambda (w) w))))
(match-define (marked T x p) sealed)
(: invalid (-> Word Word))
(define invalid x)
