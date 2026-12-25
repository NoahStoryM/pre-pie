#lang s-exp "../../base.rkt"
(require "provider.rkt" (prefix-in second: "opaque-other.rkt"))
(define (wrong [x : Hidden]) : second:Hidden x)
