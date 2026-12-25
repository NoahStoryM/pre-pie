#lang racket/base
(require "source.rkt" (for-syntax racket/base))
(provide alias)
(define-syntax alias (make-rename-transformer #'z))
