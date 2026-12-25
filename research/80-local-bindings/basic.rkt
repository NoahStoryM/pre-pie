#lang pre-pie
(define (transparent [w : Word]) : Word
  (let ([T : Type0 Word]) : T w))
(define (parallel [w : Word] [z : Word]) : (= Word w w)
  (let ([w : Word z] [v : Word w])
    : (= Word v v) (refl Word v)))
(define (parallel-check [w : Word] [z : Word]) : (= Word w w)
  (let ([w : Word z] [v : Word w]) (refl Word v)))
(define (seq-check [w : Word] [z : Word]) : (= Word z z)
  (let* ([w : Word z] [v : Word w]) (refl Word v)))
(define (seq-type [w : Word]) : Word
  (let* ([T : Type0 Word] [x : T w]) x))
(define (inferred [w : Word]) : Word
  (let ([T Word] [x w]) : Word x))
(define (expected-lambda [w : Word]) : (-> Word Word)
  (let ([x w]) (λ (v) x)))
(define (expected-pack [w : Word]) : (Pair Word Word)
  (let ([x w]) (pack x x)))
(define (annotated-lambda [w : Word]) : Word
  (let ([f : (-> Word Word) (λ (q) q)]) (f w)))
(define (annotated-pack [w : Word]) : (Pair Word Word)
  (let ([p : (Pair Word Word) (pack w w)]) p))
(define (anonymous [w : Word]) : Word
  (let ([_ : Type0 Word] [_ : Word w]) w))
(define (internal [w : Word]) : Word
  (define T Word)
  (define q : T w)
  (define (id [p : T]) : T p)
  (id q))
(define (signature [w : Word]) : Word
  (: f (-> Word Word))
  (define (f x) x)
  (define v (f w))
  v)
(define (nested-shadow [w : Word] [z : Word]) : (-> Word Word)
  (let ([x w])
    (λ ([w : Word]) : Word x)))
(define (list-local [w : Word]) : Word
  (let ([q : (List Type0 Word) (list Type0 Word Word w)])
    (match q [(list A x) x])))
(define (valid-dependent-application [x : Word]) : Word
  ((λ ([T : Type0]) : (-> T T) (λ (y) y)) Word x))
(define (large-inhabitant [w : Word]) : (Σ ([A : Type0]) A)
  (let ([q : (Σ ([A : Type0]) A) (pack Word w)]) q))
(define (small-type-expression [w : Word]) : (let ([A Word]) : Type0 A)
  w)
(define (same-seq-shadow [w : Word] [z : Word]) : (= Word z z)
  (let* ([x w] [x z]) (refl Word x)))
