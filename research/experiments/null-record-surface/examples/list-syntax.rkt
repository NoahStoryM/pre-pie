#lang racket/base
(require (only-in pre-pie/language Null null))
(provide List tuple)
;; No new mathematical syntax or implicit equality. Ordinary Racket
;; hygienic structural recursion produces fixed-length heterogeneous products.
(define-syntax List
  (syntax-rules ()
    [(_) Null]
    [(_ A As ...) (Pair A (List As ...))]))
(define-syntax tuple
  (syntax-rules ()
    [(_) null]
    [(_ x xs ...) (pack x (tuple xs ...))]))
