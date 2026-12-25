#lang pre-pie
(define (ssa [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (define x : Word a)
  (set! x (f x))
  (set! x (g x))
  x)
(define (ordinary [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (define x : Word a)
  (define x (f x))
  (define x (g x))
  x)
(define (nested [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (let* ([x : Word a] [x (f x)] [x (g x)]) x))
(define (fresh [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (let* ([x0 : Word a] [x1 (f x0)] [x2 (g x1)]) x2))
(define (normalized [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (g (f a)))
(define (unused-set [a : Word] [f : (-> Word Word)]) : Word
  (define x a)
  (set! x (f x))
  a)
(define (unused-let [a : Word] [f : (-> Word Word)]) : Word
  (let* ([x0 a] [x1 (f x0)]) a))
(define (unused-direct [a : Word] [f : (-> Word Word)]) : Word a)
(define (typed-set [a : Word]) : Word
  (define x a)
  (set! x : (-> Word Word) (λ (z) z))
  (x a))
(define (annotated [a : Word]) : Word
  (define x a)
  (set! x (ann (λ (z) z) (-> Word Word)))
  (x a))
