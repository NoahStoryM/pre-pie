#lang pre-pie
(record one ([x : Word]) #:type-name One)
(define (wrong [p : One] [one : Word]) : Word
  (match p [(one x) x]))
