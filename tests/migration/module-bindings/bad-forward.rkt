#lang pre-pie
(define (first [x : Word]) : Word (later x))
(define (later [x : Word]) : Word x)
