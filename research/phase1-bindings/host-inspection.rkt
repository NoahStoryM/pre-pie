#lang racket/base
(require "source.rkt" (for-syntax racket/base))
(begin-for-syntax
 (define d (syntax-local-value #'z))
 (displayln (struct->vector d)))
