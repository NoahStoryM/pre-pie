#lang racket/base
(require (only-in "provider.rkt" CellAPI cell-api)
         (only-in pre-pie/base [ann pie-ann]))
(provide with-type maker)
(define-syntax-rule (with-type x) (pie-ann x CellAPI))
(define-syntax-rule (maker) cell-api)
