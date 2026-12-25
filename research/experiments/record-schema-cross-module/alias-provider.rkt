#lang racket/base
(require "provider.rkt" (for-syntax racket/base))
(provide Copied copied)
(define-syntax Copied (syntax-local-value #'CellAPI))
(define-syntax copied (syntax-local-value #'cell-api))
