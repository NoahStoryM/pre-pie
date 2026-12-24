#lang pre-pie
(record Indexed ([A : U] [x : A] [F : (-> A U)]))
(: Selected (-> (Record Indexed) U))
(define (Selected p) ((get Indexed p F) (get Indexed p x)))
(: large-dependent (Pi ([p : (Record Indexed)])
  (Sigma ([T : U]) (-> (Selected p) (Selected p)))))
(define (large-dependent p)
  (with-record Indexed p ([F F] [A A] [x x])
    (pack Word (lambda (v) x))))
