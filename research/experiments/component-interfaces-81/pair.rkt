#lang pre-pie
(require "api.rkt")
(provide pair-api pair-sealed)
(define (pair-make [w : Word]) : (Pair Word Null) (pack w null))
(define (pair-read [p : (Pair Word Null)]) : Word (car Word Null p))
(define pair-api : (CellAPIType)
  (cell-api (Pair Word Null) pair-make pair-read
            (λ ([w : Word]) : (= Word (pair-read (pair-make w)) w) (refl Word w))))
(define-opaque pair-sealed : (CellAPIType) pair-api)
