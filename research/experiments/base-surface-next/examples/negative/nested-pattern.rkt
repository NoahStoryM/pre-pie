#lang pre-pie
(record one ([x : Word]) #:type-name One)
(define (wrong [p : (List One)]) : Word
  (match p [(list (one x)) x]))
