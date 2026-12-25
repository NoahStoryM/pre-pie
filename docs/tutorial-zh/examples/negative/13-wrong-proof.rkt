#lang pre-pie
(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)
(define (bad [x : Word]) : Marked
  (marked Word x (refl (-> Word Word) (lambda (w) w))))
