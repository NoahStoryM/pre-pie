#lang pre-pie
(define (bad [w : Word]) : Word
  (let ([_ : Word null]) w))
