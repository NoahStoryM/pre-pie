#lang pre-pie
(define (capture [x : Word] [z : Word]) : (= Word x x)
  (let ([y x]) (refl Word ((λ ([x : Word]) : Word y) z))))
(define (dependent [A : Type0] [x : A]) : (Π ([B : Type0] [b : B]) A)
  (let ([T A] [v x]) (λ (B b) (let ([v v]) : T v))))
(define (multi [A : Type0] [x : A] [B : Type0] [y : B]) : A
  (let ([T A] [a x] [b y]) (let* ([T T] [a a]) : T a)))
(define (parallel [x : Word] [z : Word]) : (= Word x x)
  (let ([x z] [p : (= Word x x) (refl Word x)]) p))
(define (sequential [x : Word] [z : Word]) : (= Word z z)
  (let* ([x z] [p : (= Word x x) (refl Word x)]) p))
(define (with-unused-large [w : Word]) : Word
  (let ([_ : (Σ ([A : Type0]) A) (pack Word w)]) w))
(define-opaque Hidden : (-> Word Word)
  (λ (w) (let ([x w]) x)))
