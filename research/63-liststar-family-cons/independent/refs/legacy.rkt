#lang pre-pie
(define (legacy-two [A : U] [a : A]) : (List U A) (list A a))
(define (legacy-pair [A : U] [a : A]) : (Pair A A) (cons a a))
(: legacy-empty Null)
(define legacy-empty (list))
