#lang pre-pie
(require "once-macros.rkt")
(define (only-once [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (ann (cons (one-head a) (one-tail (refl A a))) (Σ ([x : (one-ty1 A)]) (one-ty2 (= A x x)))))
