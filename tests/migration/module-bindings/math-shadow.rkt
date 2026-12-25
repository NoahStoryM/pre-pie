#lang pre-pie
(require (only-in "provider.rkt" [A Word] [id Pi])
         (prefix-in builtin: (only-in pre-pie/base Word Pi)))
(define (same [x : Word]) : Word x)
(define (pass [x : builtin:Word]) : builtin:Word (Pi x))
(define q : (builtin:Pi ([x : Word]) Word) (λ (x) x))
