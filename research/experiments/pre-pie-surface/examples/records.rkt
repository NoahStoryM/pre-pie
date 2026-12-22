#lang pre-pie
(record Typed
  ([carrier : U]
   [value : carrier]))
(: choose-from-record (Pi ([p : (Record Typed)]) (get Typed p carrier)))
(define (choose-from-record p)
  (split-record Typed p ([carrier A] [value v])
    (q (get Typed q carrier))
    v))

; The macro's x is fresh; the use-site x remains free in the generated body.
(define-syntax-rule (retain result otherwise)
  ((ann (lambda (x) result) (-> Word Word)) otherwise))
(: keep-outer (Pi ([x : Word] [y : Word]) (Id Word (retain x y) x)))
(define (keep-outer x y) (refl Word x))

(: named-constructor (-> Word (Record Typed)))
(define (named-constructor n)
  (make-record/named Typed [value n] [carrier Word]))
(: named-computation (Pi ([n : Word])
  (Id Word (get Typed (named-constructor n) value) n)))
(define (named-computation n) (refl Word n))
