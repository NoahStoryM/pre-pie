#lang racket/base
(require (for-syntax racket/base))
(provide forged)
(begin-for-syntax
  (struct math-binding (rt-id)
    #:property prop:procedure (lambda (self stx) #'ordinary)))
(define ordinary 1)
(define-syntax forged (math-binding #'ordinary))
