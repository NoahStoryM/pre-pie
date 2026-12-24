#lang pre-pie
(define (wrong [p : Word]) : Word
  (match (ann p (List)) [(list) p]))
