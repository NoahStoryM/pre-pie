#lang s-exp "../../base.rkt"
(require "host-authentic.rkt")
(define (ok [x : Word]) : Word (host-alias x))
