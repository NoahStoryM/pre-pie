#lang pre-pie
(provide transport sym trans cong dependent-cong)

; J derives the ordinary pointwise identity operations for small types.
(define (transport [A : Type0] [P : (-> A Type0)] [a : A] [b : A]
                   [p : (= A a b)] [x : (P a)])
  : (P b)
  (J p (y q (P y)) x))

(define (sym [A : Type0] [a : A] [b : A] [p : (= A a b)])
  : (= A b a)
  (J p (y q (= A y a)) (refl A a)))

(define (trans [A : Type0] [a : A] [b : A] [c : A]
               [p : (= A a b)] [q : (= A b c)])
  : (= A a c)
  (J q (y r (= A a y)) p))

(define (cong [A : Type0] [B : Type0] [f : (-> A B)] [a : A] [b : A]
              [p : (= A a b)])
  : (= B (f a) (f b))
  (J p (y q (= B (f a) (f y))) (refl B (f a))))

(define (dependent-cong [A : Type0] [B : (-> A Type0)]
                        [f : (Pi ([x : A]) (B x))]
                        [a : A] [b : A] [p : (= A a b)])
  : (= (B b) (transport A B a b p (f a)) (f b))
  (J p (y q (= (B y) (transport A B a y q (f a)) (f y)))
     (refl (B a) (f a))))
