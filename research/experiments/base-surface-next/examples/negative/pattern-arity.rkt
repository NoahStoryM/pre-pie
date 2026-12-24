#lang pre-pie
(record marked ([A : U] [x : A]) #:type-name Marked)
(define (wrong [p : Marked]) : U
  (match p [(marked A) A]))
