#lang racket/base
(require (for-syntax racket/base syntax/parse))
(provide one-head one-tail one-ty1 one-ty2)
(begin-for-syntax
  (define (make-once who)
    (define called? #f)
    (lambda (stx)
      (when called? (raise-syntax-error who "macro expanded twice in fixture" stx))
      (set! called? #t)
      (syntax-parse stx [(_ x) #'x]))))
(define-syntax one-head (make-once 'one-head))
(define-syntax one-tail (make-once 'one-tail))
(define-syntax one-ty1 (make-once 'one-ty1))
(define-syntax one-ty2 (make-once 'one-ty2))
