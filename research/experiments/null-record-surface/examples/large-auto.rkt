#lang pre-pie
(record Marked ([A : U] [x : A] [proof : (Id A x x)]))
(: large-law (Pi ([p : (Record Marked)])
                (Pi ([B : U])
                  (Id (get Marked p A) (get Marked p x) (get Marked p x)))))
(define (large-law p)
  (with-record Marked p ([A T] [x n] [proof e]) (lambda (B) e)))
