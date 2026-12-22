#lang pre-pie
(require "05-provider.rkt" "05-facade.rkt")
(imports Exposed Hidden Public pick)
(: function Exposed)
(define (function x) (pick x x))
(: sealed-same (-> Hidden Public))
(define (sealed-same x) x)
(: macro-hygiene (Pi ([x : Word] [y : Word]) (Id Word (retain x y) x)))
(define (macro-hygiene x y) (refl Word x))
