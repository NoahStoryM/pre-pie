#lang pre-pie
(require "../sealed.rkt")
(define (bad [w : Word]) : (= Word (read (create w)) w) (refl Word w))
