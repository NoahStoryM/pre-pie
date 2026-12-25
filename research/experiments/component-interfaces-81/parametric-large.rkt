#lang pre-pie
(require "api.rkt" "word.rkt" "selective.rkt")
; A genuine family of residents of a large interface, varying the concrete
; representation with a small type and value. No large type put in Type0.
(define (component [A : Type0] [a : A]) : (CellAPIType)
  (cell-api (Pair Word A)
    (λ ([w : Word]) : (Pair Word A) (pack w a))
    (λ ([p : (Pair Word A)]) : Word (car Word A p))
    (λ ([w : Word]) : (= Word w w) (refl Word w))))
(define (linked [A : Type0] [a : A] [w : Word])
  : (= Word ((cell-api-read (component A a)) ((cell-api-make (component A a)) w)) w)
  (client (component A a) w))
(define (known-j [w : Word]) : Word
  (J ((cell-api-read-make word-api) w) (y q Word) w))
(define (known-j-refl [w : Word]) : (= Word (known-j w) w) (refl Word w))
; A neutral J on an opaque proof is still well typed; not reducible by refl.
(define (held-j [w : Word]) : Word
  (J ((cell-api-read-make proof-only) w) (y q Word) w))
