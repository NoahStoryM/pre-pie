#lang pre-pie
(require "api.rkt")
(provide duplicate-api)
; The interface doesn't require every Cell to come from make.
(define (make-duplicate [w : Word]) : (Pair Word Word) (pack w w))
(define (read-first [p : (Pair Word Word)]) : Word (car Word Word p))
(define duplicate-api : (CellAPIType)
  (cell-api (Pair Word Word) make-duplicate read-first
    (λ ([w : Word]) : (= Word (read-first (make-duplicate w)) w) (refl Word w))))
