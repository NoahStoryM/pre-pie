#lang pre-pie
; A transparent local definition may name a type, then use it.
(define (transparent [w : Word]) : Word
  (let ([T : Type0 Word]) : T w))
(define (sequential [w : Word]) : Word
  (let* ([T Word] [x : T w]) x))
; Parallel RHSs refer to the old w, not the peer binding.
(define (parallel [w : Word] [z : Word]) : (= Word w w)
  (let ([w z] [x w]) (refl Word x)))
(define (ordered [w : Word] [z : Word]) : (= Word z z)
  (let* ([w z] [x w]) (refl Word x)))
; Ordinary internal definitions are transparent and sequential.
(define (local [w : Word]) : Word
  (define T Word)
  (define q : T w)
  (define (id [x : T]) : T x)
  (id q))
(define (signature [w : Word]) : Word
  (: id (-> Word Word))
  (define (id x) x)
  (id w))
; Let* can shadow repeatedly; independent nested blocks may shadow.
(define (shadow [w : Word] [z : Word]) : Word
  (let* ([w z] [w w])
    (define q w)
    (let () (define q q) q)))
; No type inference from usages, but a synthesizable unused RHS is fine.
(define (ignored [w : Word]) : Word
  (let ([unused w] [_ Word] [_ : Word w]) w))
; A bare lambda or pack can use an explicit expected type.
(define (named-lambda [w : Word]) : Word
  (let ([id : (-> Word Word) (λ (x) x)]) (id w)))
(define (large-resident [w : Word]) : (Σ ([A : Type0]) A)
  (let ([q : (Σ ([A : Type0]) A) (pack Word w)]) q))
; A match-define still uses the old abstract field split.
(define (mixed [p : (List Word Word)]) : Word
  (define q : (List Word Word) p)
  (match-define (list first second) q)
  (define answer first)
  answer)
; A correct ordinary abstract application remains valid.
(define (ordinary [w : Word]) : Word
  ((λ ([T : Type0]) : (-> T T) (λ (x) x)) Word w))

; Grouped curried abstraction is unary binding in order, even for same names.
(define repeat : (-> Word Null Null) (λ (x x) x))
(define (repeat-dependent [A : Type0] [A : Type0] [x : A]) : A x)
(define (repeat-parallel [x : Word] [z : Word]) : (= Word x x)
  (let ([x z] [x x]) (refl Word x)))
(define (repeat-ordered [x : Word] [z : Word]) : (= Word z z)
  (let* ([x z] [x x]) (refl Word x)))
