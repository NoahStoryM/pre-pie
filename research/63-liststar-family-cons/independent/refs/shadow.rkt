#lang pre-pie
(define (nearest [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A y y))
  (ann (cons a (cons a (refl A a))) (Σ ([first : A] [second : A]) (= A second second))))
(define (first [A : U] [a : A]) : (Σ ([x : A] [y : A]) (= A x x))
  (ann (cons a (cons a (refl A a))) (Σ ([first : A] [second : A]) (= A first first))))
; The second field type itself may reference the earlier selection; later tail types select nearest.
(define (dependent-second [A : U] [a : A] [f : (-> A U)] [b : (f a)])
  : (Σ ([x : A] [y : (f x)]) (= (f x) y y))
  (ann (cons a (cons b (refl (f a) b))) (Σ ([x : A] [y : (f x)]) (= (f x) y y))))
