#lang pre-pie
(define (two [a : Word] [b : Word]) : (List Word Word) (list a b))
(define (different [A : U] [a : A]) : (List U A) (list A a))
