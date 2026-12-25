#lang s-exp "../../base.rkt"
(require "native-host-macro.rkt")
(define A : U (host-word))
(define B : U (host-pi))
(define ident : B (caller-lam x))
