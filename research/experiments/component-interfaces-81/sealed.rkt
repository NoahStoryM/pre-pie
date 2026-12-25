#lang pre-pie
(require "api.rkt")
(provide published published-cell published-make published-read published-law
         public-roundtrip public-roundtrip-law agree)
; Ordinary local definitions see the representation. Only the checked seal and
; interface-shaped projections leave this module.
(define (inside-make [w : Word]) : (Pair Word Null) (pack w null))
(define (inside-read [p : (Pair Word Null)]) : Word (car Word Null p))
(define inside : (CellAPIType)
  (cell-api (Pair Word Null) inside-make inside-read
    (λ ([w : Word]) : (= Word (inside-read (inside-make w)) w) (refl Word w))))
; Inside still computes and proves identities before sealing.
(define (inside-law [w : Word]) : (= Word ((cell-api-read inside) ((cell-api-make inside) w)) w)
  (refl Word w))
(define-opaque published : (CellAPIType) inside)
(define published-cell : Type0 (cell-api-Cell published))
(define published-make : (→ Word published-cell) (cell-api-make published))
(define published-read : (→ published-cell Word) (cell-api-read published))
(define published-law : (Π ([w : Word]) (= Word (published-read (published-make w)) w))
  (cell-api-read-make published))
; Independently typed public computation; no definitional equation with the
; opaque application is asserted. A separate propositional law links them.
(define (public-roundtrip [w : Word]) : Word (inside-read (inside-make w)))
(define (public-roundtrip-law [w : Word]) : (= Word (public-roundtrip w) w) (refl Word w))
(define (agree [w : Word]) : (= Word (published-read (published-make w)) (public-roundtrip w))
  (published-law w))
