#lang racket/base
(require (only-in pre-pie/base [Word w]) (for-syntax racket/base))
(provide alias)
(define-syntax alias (make-rename-transformer #'w))
