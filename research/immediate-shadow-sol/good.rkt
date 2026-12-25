#lang pre-pie
; All three source forms must lower to same checked Core, across two groupings.
(define (same-group [x : Word] [a : Word]) : Word
 ((λ (x x) x) a x))
(define (nested [x : Word] [a : Word]) : Word
 (((λ (x) (λ (x) x)) a) x))
(define (parallel [x : Word] [a : Word]) : Word
 (let ([x a] [x x]) x))
(define (same-group-law [x : Word] [a : Word]) : (= Word (same-group x a) x) (refl Word x))
(define (nested-law [x : Word] [a : Word]) : (= Word (nested x a) x) (refl Word x))
(define (parallel-law [x : Word] [a : Word]) : (= Word (parallel x a) x) (refl Word x))
(define (sequential [x : Word] [a : Word]) : (= Word a a)
 (let* ([x a] [x x]) (refl Word x)))
; Pi domain at position2 references old A; second A is the Word inhabitant w.
(define (dep-shadow [w : Word]) : Word
 ((λ ([A : Type0] [A : A]) : Word A) Word w))
(define (dep-domain [w : Word]) : Word
 ((λ ([A : Type0] [A : A]) : Word w) Word w))
(define (sig-shadow [w : Word]) : (Σ ([A : Type0] [A : A]) Null)
 (pack Word (pack w null)))
(define id : (Π ([A : Type0] [A : Type0] [x : A]) A)
 (λ (A A x) x))
(define (id-law [w : Word]) : (= Word (id Null Word w) w) (refl Word w))
(define (typed-group [w : Word]) : Word
 ((λ ([T : Type0] [U : Type0]) : U w) Word Word))
(define (typed-spine [w : Word]) : Word
 (((λ ([T : Type0] [U : Type0]) : U w) Word) Word))
(define (parallel-annotation [A : Type0] [v : A]) : A
 (let ([A : Type0 Word] [v : A v]) v))
(define (nested-lexical [λ : (-> Word Word)] [w : Word]) : Word
 (λ w))
