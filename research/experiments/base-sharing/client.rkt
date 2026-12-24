#lang pre-pie
(require (rename-in "shared-records.rkt" [shared-law law]))
(imports E dup dup-structure law)
(: use-law
  (Pi ([x : Word] [y : Word])
    (Id E (dup (dup (pack x y))) (dup (pack x y)))))
(define (use-law x y) (law dup-structure (pack x y)))
