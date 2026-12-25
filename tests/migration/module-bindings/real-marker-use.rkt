#lang pre-pie
(require "real-marker-copy.rkt")
(define (go [x : Word]) : Word (copied x))
