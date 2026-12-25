#lang pre-pie
(: word-refl (Π ([x : Word]) (= Word x x)))
(define word-refl (refl Word))

(define (sym [A : Type0] [a : A] [b : A] [p : (= A a b)])
  : (= A b a)
  (J p (y q (= A y a)) (refl A a)))
(define (trans [A : Type0] [a : A] [b : A] [c : A]
               [p : (= A a b)] [q : (= A b c)])
  : (= A a c)
  (J q (y r (= A a y)) p))
(define (transport [A : Type0] [P : (-> A Type0)] [a : A] [b : A]
                   [p : (= A a b)] [x : (P a)])
  : (P b)
  (J p (y q (P y)) x))

; Null is contractible: evidence, not judgmental equality of any u and null.
(define (null-contract [u : Null]) : (= Null null u)
  (split u (v (= Null null v))
    ((f p) (J p (g q (= Null null (pack g q))) (refl Null null)))))

; The large Id type is formable, but public refl does not accept Type0.
(define (universe-transport [X : Type0] [p : (= Type0 Word X)] [x : Word])
  : X (J p (Y q Y) x))
