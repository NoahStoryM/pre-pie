#lang pre-pie
(require (only-in pre-pie/base [typed-list* maker] [List* Tail]))
(define (renamed [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (maker A a (= A a a) (refl A a)))
(define (renamed-type [A : U] [a : A]) : (Tail A A)
  (maker A a A a))
(define (local-shadow [typed-list* : (-> Word Word)] [w : Word]) : Word
  (typed-list* w))
(define (local-type-shadow [List* : (-> U U)] [A : U] [a : (List* A)]) : (List* A) a)
