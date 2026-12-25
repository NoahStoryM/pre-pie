#lang s-exp "../../base.rkt"
(require "../../tests/migration/constructions/count-macro.rkt")
(define (first [p : (List Word)]) : Word (split p (z Word) ((x tail) x)))
(define (once-match [p : (List Word)]) : (= Word (first p) (first p))
  (match (once p) [(list x) (exactly-once (refl Word x))]))
