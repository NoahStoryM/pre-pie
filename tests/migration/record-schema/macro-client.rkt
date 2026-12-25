#lang pre-pie
(require "host-template.rkt" (only-in "provider.rkt" word-api CellAPI))
(define (same [api : CellAPI]) : CellAPI (with-type api))
(define (shadow [CellAPI : Type0] [x : CellAPI]) : CellAPI x)
(define (provider-introduced [CellAPI : Type0] [cell-api : Type0]) :
 (Σ ([T : Type0] [m : (→ Word T)] [r : (→ T Word)]
     [p : (Π ([w : Word]) (= Word (r (m w)) w))]) Null)
 (with-type word-api))
