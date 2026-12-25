#lang pre-pie
(record simple ([x : Word]) #:type-name Simple)
(define (bad [w : Word]) : Word
  (Simple)
  w)
