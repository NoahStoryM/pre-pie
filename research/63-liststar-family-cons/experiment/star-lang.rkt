#lang pre-pie
(define (large [A : U] [a : A]) : (Σ ([X : U] [x : X]) (= X x x))
  (typed-list* U A A a (= A a a) (refl A a)))
(define (repeat [a : Word]) : (List* Word Word)
  (typed-list* Word a Word a))
(define-syntax-rule (actual-empty) (typed-list))
(define-syntax-rule (actual-null-type) (List))
(define (under-shadow [Null : U] [null : Null]) : (actual-null-type)
  (actual-empty))
(define (under-shadow-nonempty [Null : U] [null : Null]) : (Pair Null (actual-null-type))
  (typed-list Null null))
(define (local-shadow [typed-list* : (-> Word Word)] [w : Word]) : Word
  (typed-list* w))
(define (local-list-shadow [List* : (-> U U)] [T : U]) : U
  (List* T))
