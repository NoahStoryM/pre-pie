#lang racket/base
(provide make-id)
(define-syntax-rule (make-id) (lambda (x) x))
