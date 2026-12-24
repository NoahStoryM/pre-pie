#lang pre-pie
(: three (Π ([A : U] [f : (→ A A)] [law : (Π ([z : A]) (Id A (f (f z)) (f z)))] [x : A])
  (Id A (f (f (f x))) (f x))))
(define (three A f law x) (J (law x) (y p (Id A (f (f (f x))) y)) (law (f x))))
(: once (→ Word Word))
(define (once z) z)
(: once-law (Π ([z : Word]) (Id Word (once (once z)) (once z))))
(define (once-law z) (refl Word z))
(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)
(define (certificate [p : Marked]) : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))
(define (example [w : Word]) : (= Word w w)
  (certificate (marked Word w (refl Word w))))
(record idempotent
  ([A : U]
   [f : (-> A A)]
   [law : (Π ([z : A]) (= A (f (f z)) (f z)))])
  #:type-name Idempotent)
(define (three-record [p : Idempotent])
  : (Π ([x : (idempotent-A p)])
      (= (idempotent-A p) ((idempotent-f p) ((idempotent-f p) ((idempotent-f p) x))) ((idempotent-f p) x)))
  (match p [(idempotent A f law) (three A f law)]))
(: demo-record (Π ([x : Word]) (= Word (once (once (once x))) (once x))))
(define demo-record (three-record (idempotent Word once once-law)))
