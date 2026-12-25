#lang racket/base
(require (only-in pre-pie/base [Type0 universe]) (for-syntax racket/base))
(provide copy)
(define-syntax copy (syntax-local-value #'universe))
