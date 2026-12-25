#lang pre-pie
(require "provider.rkt")
(define (bad [w : Word]) : Word
  (Simple)
  w)
