#lang pre-pie
(record marked ([A : U] [x : A]) #:type-name Marked)
(define (wrong [p : Marked]) : (marked-A p)
  (match p #:motive (q (marked-A q)) [(marked A x) A]))
