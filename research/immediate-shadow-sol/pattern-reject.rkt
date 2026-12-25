#lang pre-pie
(record same ([x : Word] [y : Word]) #:type-name Same)
(define (bad [s : Same]) : Word (match s [(same x x) x]))
