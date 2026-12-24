#lang pre-pie
(require "once-macros.rkt")
(define (only-once [A : U] [a : A]) : (Pair A (= A a a))
  (typed-list*/source (one-ty1 A) (one-head a) (one-ty2 (= A a a)) (one-tail (refl A a))))
