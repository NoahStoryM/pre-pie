#lang pre-pie
(record Triple ([a : Word] [b : Word] [c : Word]))
(: repack (-> (Record Triple) (Record Triple)))
(define (repack p)
  (split p (q (Record Triple))
    ((a tail) (split tail (q (Record Triple))
                ((b c) (make-record Triple a b c))))))
(: bad-eta (Pi ([p : (Record Triple)]) (Id (Record Triple) (repack p) p)))
(define (bad-eta p) (refl (Record Triple) p))
