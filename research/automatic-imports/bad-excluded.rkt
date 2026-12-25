#lang s-exp "../../base.rkt"
(require (except-in "provider.rkt" id))
(define (wrong [x : Word]) : Word (id x))
