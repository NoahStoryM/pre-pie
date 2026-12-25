#lang racket/base
(require "source.rkt" (for-syntax racket/base))
(provide alias)
(define-syntax alias (syntax-local-value #'z))
