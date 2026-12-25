#lang racket/base
(require (prefix-in pp: pre-pie/base))
(provide (rename-out [pp:let bind] [pp:let* bind*] [pp:: sep]) local-macro)
(define-syntax-rule (local-macro v)
  (pp:let ([x pp:: pp:Word v]) x))
