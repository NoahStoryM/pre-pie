#lang pre-pie
(define (steps [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (define x a)
  (set! x (f x))
  (set! x (g x))
  x)
(define (type-change [w : Word]) : Word
  (define x Word)
  (set! x (ann w x))
  x)
(define (old-proof [a : Word] [b : Word]) : (= Word a a)
  (define x a)
  (define p : (= Word x x) (refl Word x))
  (set! x b)
  p)
