#lang pre-pie
(require (only-in pre-pie/base [match-define md]))
(define (f [p : (List Word Word)] [q : (List Word)]) : Word
  (match-define (list match-define x) (ann p (List Word Word)) : Word)
  (md (list y) (ann q (List Word)) : Word)
  y)
