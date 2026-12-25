#lang pre-pie
(require (only-in "provider.rkt" cell-api word-api))
(define (test [w : Word]) : Word
 (match word-api [(cell-api T make read law) (read (make w))]))
