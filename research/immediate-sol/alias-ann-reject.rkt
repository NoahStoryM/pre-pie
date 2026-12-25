#lang pre-pie
; A large Pi cannot be named as a Type0 resident, so use hygienic macro
; defining a type form (not eagerly recognized as literal Pi).
(define-syntax-rule (F) (Π ([T : Type0]) T))
(define (bad [w : Word]) : Word ((ann (λ (T) w) (F)) Word))
