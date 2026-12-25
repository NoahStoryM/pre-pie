#lang pre-pie
(define (one [w : Word]) : Word
  (let ([x : Word w]) x))
(define (two [w : Word]) : Word
  (let* ([x : Word w]) x))
(define (three [w : Word]) : Word
  (define x : Word w)
  x)
(define (four [w : Word]) : Word
  ((λ ([_ : Word]) : Word w) w))
(define (five [w : Word]) : Word
  (let ([x w]) x))
(define (six [w : Word]) : Word
  w)
