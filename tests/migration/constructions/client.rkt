#lang pre-pie
(require "provider.rkt" (rename-in pre-pie/base [cons* other]))
(imports factory other Carrier carrier-id alias-id)
(define (go [a : Word]) : (Σ ([x : Word]) (= Word x x))
  (factory Word a (λ (x) (= Word x x)) (refl Word a)))
(define (go2 [a : Word]) : (Σ ([x : Word]) (= Word x x))
  (other Word a (λ (x) (= Word x x)) (refl Word a)))
(define (go3 [a : Word]) : (Σ ([x : Word]) (= Word x x))
  (telescope Word a (= Word a a) (refl Word a)))
(define repeated-origin : (Σ ([f : (-> Carrier Carrier)] [g : (-> Carrier Carrier)]) (= (-> Carrier Carrier) g g))
  (list* (-> Carrier Carrier) carrier-id (-> Carrier Carrier) alias-id
         (= (-> Carrier Carrier) carrier-id alias-id) (refl (-> Carrier Carrier) carrier-id)))
