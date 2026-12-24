#lang pre-pie
(define-syntax-rule (actual-empty) (typed-list))
(define-syntax-rule (actual-null-type) (List))
(define (under-shadow [Null : U] [null : Null]) : (actual-null-type)
  (actual-empty))
(define (under-shadow-nonempty [Null : U] [null : Null])
  : (Pair Null (actual-null-type))
  (typed-list Null null))
(define (legacy-repeat [A : U] [a : A]) : (List A A) (list a a))
