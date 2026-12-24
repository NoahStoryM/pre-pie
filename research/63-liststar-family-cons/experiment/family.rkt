#lang s-exp "../base.rkt"
(: family-cons (Pi ([A : U] [a : A] [F : (-> A U)] [b : (F a)]) (Sigma ([x : A]) (F x))))
(define (family-cons A a F b) (cons a b))
(: pair-cons (Pi ([A : U] [a : A] [B : U] [b : B]) (Pair A B)))
(define (pair-cons A a B b) (family-cons A a (lambda (x) B) b))
(provide family-cons pair-cons)
