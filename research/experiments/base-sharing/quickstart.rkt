#lang pre-pie
(define-syntax-rule (unpack3 schema p (a b c) M body)
  (split (ann p (Record schema)) (whole (M whole))
    ((a rest)
      (split rest (tail (M (ann (pack a tail) (Record schema))))
        ((b c) body)))))

(record Marked
  ([A : U]
   [x : A]
   [proof : (Id A x x)]))

(: Self (-> (Record Marked) U))
(define (Self p)
  (Id (get Marked p A) (get Marked p x) (get Marked p x)))

(: certificate (Pi ([p : (Record Marked)]) (Self p)))
(define (certificate p)
  (unpack3 Marked p (A x proof) Self proof))

(: example (Pi ([x : Word]) (Id Word x x)))
(define (example x)
  (certificate
    (make-record/named Marked [x x] [A Word] [proof (refl Word x)])))
