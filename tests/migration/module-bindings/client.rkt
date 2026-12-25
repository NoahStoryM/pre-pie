#lang pre-pie
(require "facade.rkt" (prefix-in p: "provider.rkt")
         (only-in "provider.rkt" [id other]) (except-in "provider.rkt" A id secret via-private))
(define (same [x : Word]) : (= Word (renamed x) (other x)) (refl Word x))
(define (hidden [x : Hidden]) : p:A x)
(define (macro [x : Word]) : Word (via-private x))
