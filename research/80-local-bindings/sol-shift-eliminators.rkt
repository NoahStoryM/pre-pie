#lang pre-pie
(define (split-depth [A : Type0] [x : A] [p : (Σ ([B : Type0]) B)]) : A
  (let ([v x]) (split p (z A) ((B y) (let ([v v]) v)))))
(define (J-depth [A : Type0] [x : A] [z : A] [q : (= A x z)]) : (= A x x)
  (let ([v x]) (J q (y p (= A v v)) (refl A v))))
(define (local-result-dependent [A : Type0] [x : A]) : (Π ([T : Type0] [t : T]) (= A x x))
  (let ([v x]) (λ (T t) (let ([z v]) : (= A z z) (refl A z)))))
