#lang pre-pie
; The underlying dependent pair, independently of record notation.
(define (bundle [x : Word]) : (Σ ([A : Type0]) A)
  (pack Word x))
(define (bundle-carrier [p : (Σ ([A : Type0]) A)]) : Type0
  (split p (z Type0) ((A x) A)))
(define (choose [p : (Σ ([A : Type0]) A)]) : (bundle-carrier p)
  (split p (z (bundle-carrier z)) ((A x) x)))

(record marked
  ([A : Type0] [x : A] [proof : (= A x x)])
  #:type-name Marked)
(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))
(define (example [w : Word]) : (= Word w w)
  (certificate (marked Word w (refl Word w))))
(: mark-word (Π ([x : Word]) (-> (= Word x x) Marked)))
(define mark-word (marked Word))

; Transparent local bindings name an expression for dependency.
(define (from-expression [w : Word]) : (= Word w w)
  (let ([q : Marked (mark-word w (refl Word w))])
    : (= (marked-A q) (marked-x q) (marked-x q))
    (match q [(marked A x proof) proof])))
(define (from-local [w : Word]) : (= Word w w)
  (define q : Marked (mark-word w (refl Word w)))
  (match q : (= (marked-A q) (marked-x q) (marked-x q))
    [(marked A x proof) proof]))
; The old ordinary typed abstraction is still available.
(define (from-expression-lambda [w : Word]) : (= Word w w)
  ((λ ([q : Marked]) : (= (marked-A q) (marked-x q) (marked-x q))
     (match q [(marked A x proof) proof]))
   (mark-word w (refl Word w))))

(record point ([x : Word] [y : Word]) #:type-name Point)
(record renamed ([a : Word] [b : Word]) #:type-name Renamed)
(define (structural [p : Point]) : Renamed p)
(record empty-record () #:type-name EmptyRecord)
(: empty EmptyRecord)
(define empty empty-record)
; The declaration deliberately names a different binder; the bounded
; result inference does not align it automatically, so provide : Type0.
(: read-carrier (Π ([p : Marked]) Type0))
(define (read-carrier q) (match q : Type0 [(marked A x proof) A]))
