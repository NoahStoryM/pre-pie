#lang pre-pie
(require "provider.rkt")
(record other
 ([T : Type0] [m : (→ Word T)] [r : (→ T Word)]
  [p : (Π ([w : Word]) (= Word (r (m w)) w))])
 #:type-name Other)
(define (convert [a : CellAPI]) : Other a)
(define (use [w : Word]) : Word
 (match (convert word-api) [(cell-api T m r p) (r (m w))]))
