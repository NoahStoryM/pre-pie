#lang pre-pie
(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)
(: wrong (Pi ([x : Word]) Marked))
(define (wrong x) (marked Word x (refl (-> Word Word) (lambda (w) w))))
