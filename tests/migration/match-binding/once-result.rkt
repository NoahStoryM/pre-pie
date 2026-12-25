#lang pre-pie
(require "../constructions/count-macro.rkt")
(record cell ([x : Word]) #:type-name Cell)
(define (f [q : Cell]) : (once Word)
 (match q [(cell x) (exactly-once x)]))
