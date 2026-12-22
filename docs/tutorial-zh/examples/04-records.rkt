#lang pre-pie
(record Typed ([carrier : U] [value : carrier]))
(: bundle (-> Word (Record Typed)))
(define (bundle x) (make-record/named Typed [value x] [carrier Word]))
(: choose (Pi ([p : (Record Typed)]) (get Typed p carrier)))
(define (choose p) (split-record Typed p ([carrier A] [value x])
                                  (q (get Typed q carrier)) x))
(: computation (Pi ([x : Word]) (Id Word (choose (bundle x)) x)))
(define (computation x) (refl Word x))
