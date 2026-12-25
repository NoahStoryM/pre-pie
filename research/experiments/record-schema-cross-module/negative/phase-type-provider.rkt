#lang racket/base
(require (for-syntax racket/base "../provider.rkt"))
(provide fake)
(define-syntax fake (syntax-local-value #'CellAPI))
