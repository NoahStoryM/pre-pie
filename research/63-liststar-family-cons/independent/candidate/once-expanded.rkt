#lang pre-pie
(require "once-macros.rkt")
(define (only-once [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (typed-list* (one-ty1 A) (one-head a) (one-ty2 (= A a a)) (one-tail (refl A a))))
