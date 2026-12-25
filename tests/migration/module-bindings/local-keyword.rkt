#lang pre-pie
(require (prefix-in base: (only-in pre-pie/base Word Pi lambda :)))
(define (pass [Word : Type0] [x : Word]) : Word x)
(define (apply-pi [Pi : (-> base:Word base:Word)] [x : base:Word]) : base:Word (Pi x))
(define f (base:lambda ([x base:: base:Word]) base:: base:Word x))
(define (apply-local-lambda [lambda : (-> Word Word)] [x : Word]) : Word (lambda x))
