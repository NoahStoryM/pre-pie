#lang pre-pie
(require "provider.rkt")
(define (bad [w : Word]) : Word
  (: x Word)
  (Simple)
  w)
