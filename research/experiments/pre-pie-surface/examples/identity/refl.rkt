#lang pre-pie
(: R (Pi ([A : U] [x : A]) (Id A x x)))
(define (R) (refl))
(: use (Pi ([r : (Pi ([A : U] [x : A]) (Id A x x))]
           [x : Word])
         (Id Word x x)))
(define (use r x) ((r Word) x))
(: p (Pi ([x : Word]) (Id Word x x)))
(define (p) (R Word))
(: q (Pi ([x : Word])
         (Id Word (J (use R x) (y h Word) x) (((x))))))
(define (q x) (lambda () (refl Word x)))

(: word-code (Pi () U))
(define (word-code) (Word))
(define-syntax-rule (m) Word)
(: macro-code U)
(define (macro-code) (m))

; local ordinary binding can shadow the prelude function.
(: local (-> Word Word))
(define (local refl) ((refl)))

(: transport-word (Pi ([x : Word]) (Id Word
  (J (p x) (y h Word) x) x)))
(define (transport-word x) (refl Word x))
