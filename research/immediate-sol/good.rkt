#lang pre-pie
(require (for-syntax racket/base))
(define (one-let [w : Word]) : Word
  (let ([T : Type0 Word]) : T w))
(define (one-typed [w : Word]) : Word
  ((λ ([T : Type0]) : T w) Word))
(define (one-ann [w : Word]) : Word
  ((ann (λ (X) w) (Π ([T : Type0]) T)) Word))
(define (one-bare [w : Word]) : Word
  ((λ (T) w) Word))
(define (partial [w : Word]) : (-> Word Word)
  ((λ ([T : Type0] [x : T]) : T w) Word))
(define (all [w : Word]) : Word
  ((λ ([T : Type0] [U : Type0]) : U w) Word Word))
(define (dep [w : Word]) : Word
  ((λ ([T : Type0] [x : T]) : T x) Word w))
(define (dep-ann [w : Word]) : Word
  ((ann (λ (A v) v) (Π ([T : Type0] [x : T]) T)) Word w))
(define (caller [x : Word] [z : Word]) : (= Word x x)
  (refl Word ((λ ([x : Word] [y : Word]) : Word y) z x)))
(define (over [w : Word]) : Word
  ((λ ([T : Type0]) : (-> T T) (λ (x) x)) Word w))
(define (empty [w : Word]) : Word ((λ () w)))
(define-syntax (operator-once stx)
  (syntax-case stx ()
    [(_ w) (begin (displayln "OPERATOR_ONCE") #'(λ ([T : Type0]) : T w))]))
(define (macro-op [w : Word]) : Word ((operator-once w) Word))
(define-syntax (argument-once stx)
  (syntax-case stx ()
    [(_) (begin (displayln "ARGUMENT_ONCE") #'Word)]))
(define (macro-arg [w : Word]) : Word
  ((λ ([T : Type0]) : T w) (argument-once)))
