#lang pre-pie
(require "alias-provider.rkt")
(define (id [A : universe] [x : A]) : A x)
