#lang pre-pie
(record cell ([v : Null]) #:type-name Cell)
(define-opaque sample : Cell (cell null))
(define-opaque other : Cell (cell null))
(define-syntax-rule (sample-expansion) sample)
(provide sample other sample-expansion)
