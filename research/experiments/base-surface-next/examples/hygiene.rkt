#lang pre-pie
(record one ([x : Word]) #:type-name One)
(define-syntax-rule (pick-outer term external)
  (match term : Word [(one x) external]))
(define (outer [p : One] [x : Word]) : Word
  (pick-outer p x))
(: outer-beta (Pi ([x : Word] [y : Word]) (= Word (outer (one x) y) y)))
(define (outer-beta x y) (refl Word y))
; The inline declaration has the same lexical binders as its desugared Pi.
(: id (Π ([A : U] [x : A]) A))
(define (id A x) x)
(define (inline-id [A : U] [x : A]) : A x)
(: exact (Pi ([A : U] [x : A]) (= A (id A x) (inline-id A x))))
(define (exact A x) (refl A x))
; Inline opaque form follows stock opacity, without revealing its body.
(define-opaque (hidden-id [x : Word]) : Word x)
(: opaque-copy (-> Word Word))
(define opaque-copy hidden-id)
