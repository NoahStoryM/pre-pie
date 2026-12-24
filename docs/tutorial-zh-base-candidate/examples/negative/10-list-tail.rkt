#lang pre-pie
(define (bad [p : (Pair Word Word)]) : Word
  (match (ann p (List Word)) [(list x) x]))
