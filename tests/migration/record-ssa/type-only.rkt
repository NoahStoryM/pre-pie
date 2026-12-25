#lang pre-pie
(require (only-in "provider.rkt" Marked))
(define (build [w : Word]) : Marked
  (define x w)
  (set! x (make-record/named Marked [A Word] [x x] [proof (refl Word x)]))
  x)
