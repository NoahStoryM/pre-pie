#lang pre-pie
(define (id1 [A : Type0] [x : A]) : A x)
(define id2 (λ ([A : Type0] [x : A]) : A x))
(define id3 (ann (λ (A x) x) (Π ([A : Type0] [x : A]) A)))
(: id4 (Π ([A : Type0] [x : A]) A))
(define id4 (lambda (A x) x))

(define (same [x : Word]) : (= Word (id1 Word x) (id4 Word x))
  (refl Word (id3 Word (id2 Word x))))

(define word-id (ann (id2 Word) (-> Word Word)))
(define (anonymous [x : Word]) : Word
  ((lambda ([y : Word]) : Word y) x))

; Still checks the explicit result annotation at zero arity.
(define empty (λ () : Null null))

(define id5 : (Π ([A : Type0] [x : A]) A) (λ (A x) x))
(define ((id6 [A : Type0]) [x : A]) : A x)
(define (curried [x : Word]) : (= Word (id5 Word x) (id6 Word x))
  (refl Word x))
