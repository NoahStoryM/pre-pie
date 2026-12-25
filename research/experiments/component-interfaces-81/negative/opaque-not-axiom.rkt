#lang pre-pie
(require "../api.rkt")
(define-opaque bad : (Π ([a : Word] [b : Word]) (= Word a b)) (λ ([a : Word] [b : Word]) : (= Word a b) (refl Word a)))
