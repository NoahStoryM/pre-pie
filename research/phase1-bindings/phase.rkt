#lang s-exp "../../base.rkt"
(require (for-syntax racket/base))
(define-syntax (phase-macro stx)
  (syntax-case stx () [(_ x) #'x]))
(define (ok [x : Word]) : Word (phase-macro x))
