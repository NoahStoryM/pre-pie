#lang s-exp "../../base.rkt"
;; A retained historical zero-field special case: no actual Split.
(define idw : (-> Word Word) (λ (w) w))
(define p : Null null)
(define (second [n : Null]) : (= (-> Word Word) idw (split n (z (-> Word Word)) ((f e) f)))
 (split n (z (= (-> Word Word) idw (split z (q (-> Word Word)) ((f e) f)))) ((f e) e)))
(define result : (= (= (-> Word Word) idw idw) (second p) (second p))
 (match p : (= (= (-> Word Word) idw idw) (second p) (second p))
  [(list) (refl (= (-> Word Word) idw idw) (second p))]))
