#lang pre-pie
(define (f [p : (List Word Word)] [q : (List Word)]) : Word
  (match-define (list match-define x) (ann p (List Word Word)) : Word)
  (match-define (list y) (ann q (List Word)) : Word)
  y)
