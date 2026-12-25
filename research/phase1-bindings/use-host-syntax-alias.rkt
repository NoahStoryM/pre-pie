#lang s-exp "../../base.rkt"
(require "host-syntax-alias.rkt" "source.rkt")
(define (agree [x : Word]) : (= Word (alias x) (z x)) (refl Word x))
