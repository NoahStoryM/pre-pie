#lang pre-pie
(require "05-provider.rkt" "05-facade.rkt")
(: function Exposed)
(define (function x) (pick x x))
(define (sealed-same [x : Hidden]) : Public x)
(define (macro-hygiene [x : Word] [y : Word]) : (= Word (retain x y) x)
  (refl Word x))

; Type schema and constructor are independently exported and renamed.
(define (read-imported [p : PublicMarked]) : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(public-marked A x proof) proof]))
(define (construct-imported [w : Word]) : Marked
  (public-marked Word w (refl Word w)))

; Structural compatibility does not require sharing a schema name.
(record another ([T : Type0] [v : T] [e : (= T v v)]) #:type-name Other)
(define (new [x : Word]) : Other (marked Word x (refl Word x)))
(define (read-new [x : Word]) : (= Word (marked-x (new x)) x) (refl Word x))
(: imported-proof (= token-A token-x token-x))
(define imported-proof token-proof)
