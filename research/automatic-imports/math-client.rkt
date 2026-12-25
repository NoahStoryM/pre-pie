#lang pre-pie
(require pre-pie/math
         (only-in pre-pie/math [sym reverse-proof])
         (except-in pre-pie/math sym)
         (rename-in (only-in pre-pie/math sym) [sym alias-proof])
         (prefix-in p: (only-in pre-pie/math sym)))
(define (main [A : U] [x : A] [y : A] [h : (= A x y)]) : (= A y x)
  (reverse-proof A x y h))
(define (other [A : U] [x : A] [y : A] [h : (= A x y)]) : (= A y x)
  (p:sym A x y h))
