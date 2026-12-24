#lang pre-pie
(define (bad [x : Word]) : Word
  (car (cons x null)))
