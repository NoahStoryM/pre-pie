#lang pre-pie
(require "api.rkt" "word.rkt" "sealed.rkt" "facade.rkt")
(define (same-origin [x : shared-cell]) : published-cell x)
(define (same-origin-other-direction [x : (cell-api-Cell published)])
  : (cell-api-Cell via-facade) x)
(define (split-client [w : Word]) : Word
  (published-read (make-in-facade w)))

; Same explicit dictionary dependency shared across two functions.
(define (producer [s : (CellAPIType)] [w : Word]) : (cell-api-Cell s)
  ((cell-api-make s) w))
(define (consumer [s : (CellAPIType)] [c : (cell-api-Cell s)]) : Word
  ((cell-api-read s) c))
(define (linked [w : Word]) : Word
  (consumer via-facade (producer published w)))

; Application of pure functions is not generative module instantiation.
(define (identity-component [s : (CellAPIType)]) : (CellAPIType) s)
(define first : (CellAPIType) (identity-component word-api))
(define second : (CellAPIType) (identity-component word-api))
(define (repeat-transparent [c : (cell-api-Cell first)]) : (cell-api-Cell second) c)
(define-opaque opaque-component : (Π ([s : (CellAPIType)]) (CellAPIType))
  (λ ([s : (CellAPIType)]) : (CellAPIType) s))
(define once : (CellAPIType) (opaque-component word-api))
(define twice : (CellAPIType) (opaque-component word-api))
(define (repeat-opaque [c : (cell-api-Cell once)]) : (cell-api-Cell twice) c)

; Field labels/constructor names do not introduce fresh identity.
(record another
  ([T : Type0]
   [mk : (→ Word T)]
   [rd : (→ T Word)]
   [ok : (Π ([w : Word]) (= Word (rd (mk w)) w))])
  #:type-name Another)
(define alternate : Another word-api)
(define (same-structural [w : Word]) : (another-T alternate) w)
