#lang pre-pie
(require "api.rkt")
; Same interface without imported schema or public type macro.
(define (from-explicit
  [a : (Σ ([T : Type0] [mk : (→ Word T)] [rd : (→ T Word)]
             [ok : (Π ([w : Word]) (= Word (rd (mk w)) w))]) Null)]
  [w : Word])
  : (= Word ((cell-api-read a) ((cell-api-make a) w)) w)
  (client a w))
