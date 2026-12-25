#lang racket/base
(require (only-in pre-pie/base [Word pp-word]) (for-syntax racket/base))
(provide alias)
(define-syntax alias (syntax-local-value #'pp-word))
