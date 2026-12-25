#lang s-exp "../../base.rkt"
(require "host-rename.rkt" "source.rkt")
(define (agree [x : Word]) : (= Word (alias x) (z x)) (refl Word x))
