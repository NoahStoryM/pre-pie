#lang s-exp "../../base.rkt"
(require "native-host-macro.rkt")
(define ident : (-> Word Word) (host-lam x))
