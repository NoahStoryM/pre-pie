#lang pre-pie
(require "sealed.rkt" (only-in "provider.rkt" CellAPI cell-api))
(define (use [w : Word]) : (= Word (read (create w)) w) (law w))
(define (abstract-reader [api : CellAPI] [w : Word]) : Word
 (match api [(cell-api T make decode proof) (decode (make w))]))
