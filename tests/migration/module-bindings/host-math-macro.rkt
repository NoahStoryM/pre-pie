#lang racket/base
(require (prefix-in pp: pre-pie/base))
(provide make-id make-type)
(define-syntax-rule (make-id) (pp:lambda (x) x))
(define-syntax-rule (make-type) (pp:Pi ([x pp:: pp:Word]) pp:Word))
