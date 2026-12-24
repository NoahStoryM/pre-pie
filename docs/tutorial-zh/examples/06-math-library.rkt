#lang pre-pie
(require pre-pie/math)
(imports transport sym trans cong dependent-cong
         unit-contract unit-elim null-contract
         pair-swap pair-swap-involutive pair-assoc-left pair-assoc-right
         pair-assoc-left-right pair-assoc-right-left
         pair-unit-left-intro pair-unit-left-elim
         pair-unit-left-intro-elim pair-unit-left-elim-intro
         pair-unit-right-intro pair-unit-right-elim
         pair-unit-right-intro-elim pair-unit-right-elim-intro)

; Actual checked clients of ordinary library definitions.
(define (back [a : Word] [b : Word] [p : (= Word a b)]) : (= Word b a)
  (sym Word a b p))
(define (there-back [a : Word] [b : Word] [p : (= Word a b)]) : (= Word a a)
  (trans Word a b a p (back a b p)))

(define (cong-example [x : Word] [y : Word] [p : (= Word x y)])
  : (= (Pair Word Word) (cons x x) (cons y y))
  (cong Word (Pair Word Word) (lambda (w) (cons w w)) x y p))
(define (dependent-example [x : Word] [y : Word] [p : (= Word x y)])
  : (= (= Word y y)
       (transport Word (lambda (w) (= Word w w)) x y p (refl Word x))
       (refl Word y))
  (dependent-cong Word (lambda (w) (= Word w w))
                 (refl Word) x y p))

(define (known-unit [u : Null]) : (= Null null u) (unit-contract u))
(define (also-known-unit [u : Null]) : (= Null null u) (null-contract u))
(define (unit-compute [a : Word])
  : (= Word (unit-elim (lambda (u) Word) a null) a)
  (refl Word a))

; Non-symmetric layouts give a less trivial swap test.
(define (swap-law [p : (Pair Word (-> Word Word))])
  : (= (Pair Word (-> Word Word))
       (pair-swap (-> Word Word) Word (pair-swap Word (-> Word Word) p)) p)
  (pair-swap-involutive Word (-> Word Word) p))

(define (assoc-law [p : (Pair Word (Pair (-> Word Word) Null))])
  : (= (Pair Word (Pair (-> Word Word) Null))
       (pair-assoc-right Word (-> Word Word) Null
         (pair-assoc-left Word (-> Word Word) Null p)) p)
  (pair-assoc-left-right Word (-> Word Word) Null p))
(define (assoc-other-law [p : (Pair (Pair Word (-> Word Word)) Null)])
  : (= (Pair (Pair Word (-> Word Word)) Null)
       (pair-assoc-left Word (-> Word Word) Null
         (pair-assoc-right Word (-> Word Word) Null p)) p)
  (pair-assoc-right-left Word (-> Word Word) Null p))

(define (left-point [a : Word])
  : (= Word (pair-unit-left-elim Word (pair-unit-left-intro Word a)) a)
  (pair-unit-left-intro-elim Word a))
(define (left-point-other [p : (Pair Null Word)])
  : (= (Pair Null Word) (pair-unit-left-intro Word (pair-unit-left-elim Word p)) p)
  (pair-unit-left-elim-intro Word p))
(define (right-point [a : Word])
  : (= Word (pair-unit-right-elim Word (pair-unit-right-intro Word a)) a)
  (pair-unit-right-intro-elim Word a))
(define (right-point-other [p : (Pair Word Null)])
  : (= (Pair Word Null) (pair-unit-right-intro Word (pair-unit-right-elim Word p)) p)
  (pair-unit-right-elim-intro Word p))
