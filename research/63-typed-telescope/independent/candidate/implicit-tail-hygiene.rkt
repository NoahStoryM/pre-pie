#lang pre-pie
(define-syntax-rule (actual-empty) (typed-list))
(define-syntax-rule (actual-null-type) (List))
(define (under-shadow [Null : U] [null : Null]) : (actual-null-type)
  (actual-empty))
(define (under-shadow-nonempty [Null : U] [null : Null])
  : (Pair Null (actual-null-type))
  (typed-list Null null))
(define (builtin-selected) : (Σ ([T : U]) T)
  (typed-cons U Null Null null))
(define (local-shadow [typed-cons : (-> Word Word)] [w : Word]) : Word
  (typed-cons w))
(define (local-list-shadow [typed-list : (-> Word Word)] [w : Word]) : Word
  (typed-list w))
