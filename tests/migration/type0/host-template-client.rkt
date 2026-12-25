#lang pre-pie
(require "host-template.rkt")
(define (id [A : (universe)] [x : A]) : A x)
