#lang pre-pie
(define (bad [x : Word]) : Word
  (car (pack x null)))
