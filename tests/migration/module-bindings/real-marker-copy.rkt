#lang racket/base
(require "provider.rkt" (for-syntax racket/base))
(provide copied)
(define-syntax copied (syntax-local-value #'id))
