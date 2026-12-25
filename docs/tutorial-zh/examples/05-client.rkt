#lang pre-pie
(require "05-provider.rkt" "05-facade.rkt")
(: function Exposed)
(define (function x) (pick x x))
(define (sealed-same [x : Hidden]) : Public x)
(define (macro-hygiene [x : Word] [y : Word]) : (= Word (retain x y) x)
  (refl Word x))

; Schemas are local here; import ordinary mathematical constructors/selectors.
(record another ([T : Type0] [v : T] [e : (= T v v)]) #:type-name Other)
(define (new [x : Word]) : Other (marked Word x (refl Word x)))
(define (read-new [x : Word]) : (= Word (marked-x (new x)) x) (refl Word x))
(: imported-proof (= token-A token-x token-x))
(define imported-proof token-proof)
