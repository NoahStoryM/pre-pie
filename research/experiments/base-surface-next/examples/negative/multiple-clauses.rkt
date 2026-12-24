#lang pre-pie
(define (wrong [p : (List Word)]) : Word
  (match p [(list x) x] [(list y) y]))
