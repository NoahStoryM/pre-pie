#lang pre-pie
(record Marked ([A : U] [x : A] [proof : (Id A x x)]))
(: bad (-> Word (Record Marked)))
(define (bad x) (make-record/named Marked [A Word] [x Word] [proof (refl Word x)]))
