#lang racket/base
(require (for-syntax racket/base))
(provide fake)
(begin-for-syntax (struct math-binding (rt-id)
  #:property prop:procedure (lambda (self stx) (raise-syntax-error 'fake "not a term" stx))))
(define raw 17)
(define-syntax fake (math-binding #'raw))
