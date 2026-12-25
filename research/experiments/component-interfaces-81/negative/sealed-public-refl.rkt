#lang pre-pie
(require "../sealed.rkt")
(define (bad [w : Word]) : (= Word (published-read (published-make w)) (public-roundtrip w)) (refl Word w))
