#lang s-exp "../../base.rkt"
(provide A Hidden id sealed unused via-private)
(define A : U Word)
(define-opaque Hidden : U Word)
(define (id [w : Word]) : Word w)
(define (sealed [w : Hidden]) : Hidden w)
(define (unused [w : Word]) : Word w)
(define (private [w : Word]) : Word w)
(define-syntax-rule (via-private a) (private a))
