#lang racket/base
(require (prefix-in p: pre-pie/base))
(provide universe)
(define-syntax-rule (universe) p:Type0)
