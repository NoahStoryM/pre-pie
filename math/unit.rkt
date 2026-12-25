#lang pre-pie
(provide unit-elim unit-contract null-contract)

; Reuses the exact transparent Null/null from Base. The motive is small;
; a large motive can be written directly with split and J.
(define (unit-elim [C : (-> Null Type0)] [k : (C null)] [p : Null])
  : (C p)
  (split p (z (C z))
    ((x e) (J e (y q (C (pack y q))) k))))

(define (unit-contract [p : Null]) : (= Null null p)
  (unit-elim (lambda (z) (= Null null z)) (refl Null null) p))

(: null-contract (Pi ([p : Null]) (= Null null p)))
(define null-contract unit-contract)
