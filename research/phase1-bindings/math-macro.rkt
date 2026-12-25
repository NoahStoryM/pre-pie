#lang s-exp "../../base.rkt"
(provide local-lam local-pi local-word)
(define-syntax-rule (local-lam x) (lambda (x) x))
(define-syntax-rule (local-pi) (Pi ([x : Word]) Word))
(define-syntax-rule (local-word) Word)
