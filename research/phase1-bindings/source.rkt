#lang s-exp "../../base.rkt"
(provide V opaque z id hidden-call)
(define V : U Word)
(define-opaque opaque : U Word)
(define (z [x : Word]) : Word x)
(define (id [x : opaque]) : opaque x)
(define (hidden [x : Word]) : Word x)
(define-syntax-rule (hidden-call x) (hidden x))
