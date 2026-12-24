#lang pre-pie
(define-syntax-rule (typed-id) (λ ([x : Word]) : Word x))
(define invalid (typed-id))
