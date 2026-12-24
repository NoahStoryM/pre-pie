#lang pre-pie
(: ZeroPiWord (Pi () U))
(define (ZeroPiWord) (Word))
(: unchanged (Pi () (-> Word Word)))
(define (unchanged) (lambda () (lambda (x) ((x)))))
(: zero-beta (Pi ([x : Word]) (Id Word (unchanged x) x)))
(define (zero-beta x) (refl Word x))

; Null remains an ordinary definition; public refl is a small-carrier function.
(: A U)
(define A (-> Word Word))
(: a A)
(define a (lambda (x) x))
(: Null U)
(define Null (Sigma ([x : A]) (Id A a x)))
(: null Null)
(define null (pack a (refl A a)))
(: null-path (Pi ([p : Null]) (Id Null null p)))
(define (null-path p)
  (split p (z (Id Null null z))
    ((x q) (J q (y eq (Id Null null (pack y eq))) (refl Null null)))))
(: path-beta (Id (Id Null null null) (null-path null) (refl Null null)))
(define path-beta (refl (Id Null null null) (refl Null null)))

; Prior one-field representation is just the field, no unit tail.
(record One ([only : Word]))
(: create (-> Word (Record One)))
(define (create x) (make-record One x))
(: raw-is-record (-> Word (Record One)))
(define (raw-is-record x) x)
(: unbox (-> (Record One) Word))
(define (unbox p) (get One p only))
(: one-beta (Pi ([x : Word]) (Id Word (unbox (create x)) x)))
(define (one-beta x) (refl Word x))

; Multi-field representation is structural even when field labels differ.
(record Left ([x : Word] [y : Word]))
(record Right ([first : Word] [second : Word]))
(: rename-fields (-> (Record Left) (Record Right)))
(define (rename-fields p) p)
(: picked (Pi ([x : Word] [y : Word]) (Id Word
   (get Right (rename-fields (make-record/named Left [y y] [x x])) first) x)))
(define (picked x y) (refl Word x))

; A telescope with dependencies: A is bound before x and x before proof.
(record Marked ([carrier : U] [x : carrier] [proof : (Id carrier x x)]))
(: mark (-> A (Record Marked)))
(define (mark x)
  (make-record/named Marked [proof (refl A x)] [x x] [carrier A]))
(: red (Pi ([x : A]) (Id A (get Marked (mark x) x) x)))
(define (red x) (refl A x))

; Nested binder domains use outer A, body uses newly bound A.
(: shadow (Pi ([A : U] [f : (-> A U)]) (Pi ([A : A]) U)))
(define (shadow A f) (lambda (A) (f A)))
(: shadow-check (Pi ([x : Word]) (shadow Word (lambda (z) (Id Word z z)) x)))
(define (shadow-check x) (refl Word x))
(: chooses-inner (Pi ([x : Word]) (-> Word Word)))
(define (chooses-inner x) (lambda (x) x))
(: inner-beta (Pi ([x : Word] [y : Word]) (Id Word (chooses-inner x y) y)))
(define (inner-beta x y) (refl Word y))
