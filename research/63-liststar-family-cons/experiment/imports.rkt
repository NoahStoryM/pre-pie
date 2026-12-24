#lang s-exp "../base.rkt"
(: A U)
(define-opaque A Word)
(: a (-> A A))
(define (a x) x)
(provide A a)
