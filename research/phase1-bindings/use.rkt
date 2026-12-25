#lang s-exp "../../base.rkt"
(require "public.rkt" (prefix-in p: "source.rkt"))
(define (opaque-alias [x : O]) : p:opaque (opaque-id x))
(define (same [x : Word]) : (= Word (z2 x) (p:z x)) (refl Word x))
(define (from-macro [x : Word]) : Word (hidden-call x))
