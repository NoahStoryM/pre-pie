#lang s-exp "../../base.rkt"
(require "facade.rkt" (prefix-in p: "provider.rkt") (only-in "provider.rkt" [id other]))
(define (same [x : Word]) : (= Word (pass x) (other x)) (refl Word x))
(define (id-hidden [x : Private]) : p:Hidden x)
(define (mac [x : Word]) : Word (via-private x))
