#lang pre-pie
(define (renamed [A : U] [a : A]) : (Σ ([x : A]) (= A x x))
  (ann (cons a (refl A a)) (Σ ([x : A]) (= A x x))))
(define (renamed-type [A : U] [a : A]) : (Pair A A)
  (ann (cons a a) (Σ ([x : A]) A)))
(define (local-shadow [typed-list* : (-> Word Word)] [w : Word]) : Word
  (typed-list* w))
(define (local-type-shadow [List* : (-> U U)] [A : U] [a : (List* A)]) : (List* A) a)
