#lang pre-pie
(provide CellAPIType ReaderAPIType cell-api cell-api-Cell cell-api-make cell-api-read cell-api-read-make
         reader-api reader-api-get reader-api-get-make client derive)
(define-syntax-rule (CellAPIType)
  (Σ ([Cell : Type0]
      [make : (→ Word Cell)]
      [read : (→ Cell Word)]
      [read-make : (Π ([w : Word]) (= Word (read (make w)) w))]) Null))

(define-syntax-rule (ReaderAPIType)
  (Σ ([get : (→ Word Word)]
      [get-make : (Π ([w : Word]) (= Word (get w) w))]) Null))

(record cell-api
  ([Cell : Type0]
   [make : (→ Word Cell)]
   [read : (→ Cell Word)]
   [read-make : (Π ([w : Word]) (= Word (read (make w)) w))])
  #:type-name CellAPI)

(define (client [api : CellAPI] [w : Word])
  : (= Word ((cell-api-read api) ((cell-api-make api) w)) w)
  ((cell-api-read-make api) w))

(record reader-api
  ([get : (→ Word Word)]
   [get-make : (Π ([w : Word]) (= Word (get w) w))])
  #:type-name ReaderAPI)

(define (derive [api : CellAPI]) : ReaderAPI
  (reader-api (λ ([w : Word]) : Word ((cell-api-read api) ((cell-api-make api) w)))
              (client api)))

; Schema syntax is usable here, so unpacks a dependent law via a local pattern.
(define (client-pattern [api : CellAPI] [w : Word])
  : (= Word ((cell-api-read api) ((cell-api-make api) w)) w)
  (match api [(cell-api C make read law) (law w)]))
