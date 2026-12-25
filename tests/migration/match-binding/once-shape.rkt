#lang pre-pie
(require "../constructions/count-macro.rkt")
(define (f [p : (List (once Word))]) : Word
 (match p [(list x) (exactly-once x)]))
