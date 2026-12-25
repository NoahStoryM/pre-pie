#lang racket/base
(require (for-syntax racket/base) (only-in pre-pie/base [Word PieWord] [Null PieNull]))
(provide field-type)
(begin-for-syntax (define count 0))
(define-syntax (field-type stx)
 (set! count (add1 count))
 (when (> count 1) (raise-syntax-error 'field-type "provider field macro repeated" stx))
 #'PieWord)
