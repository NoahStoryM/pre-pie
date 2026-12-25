#lang pre-pie
(provide Marked marked sealed)
(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)
(define-opaque (sealed [w : Word]) : Marked
  (marked Word w (refl Word w)))
