#lang pre-pie
(require (prefix-in r: "facade.rkt"))
(define (version [w : Word]) : r:API
  (define x w)
  (r:next x (r:assemble Word x (refl Word x)))
  x)
(define (fresh [w : Word]) : r:API
  (let* ([x0 w] [x1 (r:assemble Word x0 (refl Word x0))]) x1))
