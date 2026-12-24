#lang pre-pie
(record Indexed ([A : U] [x : A] [F : (-> A U)]))
(: Selected (-> (Record Indexed) U))
(define (Selected p) ((get Indexed p F) (get Indexed p x)))
(: invalid (Pi ([p : (Record Indexed)]) (Selected p)))
(define (invalid p)
  (with-record Indexed p ([A A] [x x] [F F]) x))
