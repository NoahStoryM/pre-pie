#lang pre-pie
(: bad (Pi ([p : (Pair Word Word)])
           (Id (Pair Word Word) (pack (car p) (cdr p)) p)))
(define (bad p) (refl (Pair Word Word) p))
