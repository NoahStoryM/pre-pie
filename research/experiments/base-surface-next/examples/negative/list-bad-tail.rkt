#lang pre-pie
(define (wrong [p : (Pair Word Word)]) : Word
  (match (ann p (List Word)) [(list x) x]))
