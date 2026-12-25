#lang pre-pie
(require "forgery-host.rkt")
(define (bad [x : Fake]) : Fake x)
