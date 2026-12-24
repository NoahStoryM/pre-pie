#lang pre-pie
(define (wrong [p : (List Word Word)]) : Word
  (match p [(list x x) x]))
