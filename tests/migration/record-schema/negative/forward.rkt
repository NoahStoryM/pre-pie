#lang pre-pie
(define (too-early [x : Later]) : Later x)
(record later ([w : Word]) #:type-name Later)
