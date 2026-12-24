#lang pre-pie
(define-opaque sealed : (-> Word Word) (λ (x) x))
(define (bad [x : Word]) : (= Word (sealed x) x) (refl Word x))
