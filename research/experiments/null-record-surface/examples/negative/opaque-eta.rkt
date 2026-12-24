#lang pre-pie
(record One ([x : Word]))
(: repack (Pi ([p : (Record One)]) (Id (Record One) p (make-record One (get One p x)))))
(define (repack p) (refl (Record One) p))
