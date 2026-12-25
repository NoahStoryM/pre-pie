#lang pre-pie
(provide Simple simple Wrap wrap wrap-x wrap-proof)
(record simple ([x : Word]) #:type-name Simple)
(define-opaque Hidden : Type0 Word)
(record wrap
  ([x : (let ([T : Type0 Hidden]) T)]
   [proof : (= (let* ([T : Type0 Hidden] [T : Type0 T]) T) x x)])
  #:type-name Wrap)
