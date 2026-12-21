; All names below are ordinary checked library definitions.
(: transport (Pi ([A : U] [P : (-> A U)] [a : A] [b : A] [q : (Id A a b)]) (-> (P a) (P b))))
(define (transport A P a b q k) (J q (y p (P y)) k))

(: sym (Pi ([A : U] [a : A] [b : A]) (-> (Id A a b) (Id A b a))))
(define (sym A a b q) (J q (y p (Id A y a)) refl))

(: trans (Pi ([A : U] [a : A] [b : A] [c : A]) (-> (Id A a b) (Id A b c) (Id A a c))))
(define (trans A a b c p q) (J q (y r (Id A a y)) p))

(: cong (Pi ([A : U] [B : U] [f : (-> A B)] [a : A] [b : A]) (-> (Id A a b) (Id B (f a) (f b)))))
(define (cong A B f a b q) (J q (y p (Id B (f a) (f y))) refl))

(: dependent-cong
   (Pi ([A : U] [B : (-> A U)] [f : (Pi ([x : A]) (B x))]
        [a : A] [b : A] [q : (Id A a b)])
       (Id (B b) (transport A B a b q (f a)) (f b))))
(define (dependent-cong A B f a b q)
  (J q (y p (Id (B y) (transport A B a y p (f a)) (f y))) refl))

; Large carrier, large motive, and a closed neutral with sealed proof.
(: universe-transport (Pi ([X : U] [q : (Id U Word X)]) (-> Word X)))
(define (universe-transport X q w) (J q (Y p Y) w))
(: sealed (Id U Word Word))
(define-opaque sealed refl)
(: closed-neutral U)
(define closed-neutral (J sealed (X p U) Word))

; Null and List are not syntax. Null is the total path space of a.
(: A U)
(define A (-> Word Word))
(: a A)
(define a (lambda (x) x))
(: Null U)
(define Null (Sigma ([x : A]) (Id A a x)))
(: null Null)
(define null (cons a refl))
(: unit-elim (Pi ([C : (-> Null U)] [k : (C null)] [p : Null]) (C p)))
(define (unit-elim C k p)
  (split p (z (C z)) ((x e) (J e (y q (C (pack y q))) k))))
(: unit-contract (Pi ([p : Null]) (Id Null null p)))
(define (unit-contract p) (unit-elim (lambda (z) (Id Null null z)) refl p))
(: unit-beta (Id Null null null))
(define unit-beta (unit-contract null))
(: unit-large-beta U)
(define unit-large-beta (split null (z U) ((x e) (J e (y q U) Word))))

; Uniform right-associated heterogeneous products with a unit tail.
(: Tuple0 U)
(define Tuple0 Null)
(: tuple0 Tuple0)
(define tuple0 null)
(: Tuple1 U)
(define Tuple1 (Pair A Null))
(: tuple1 Tuple1)
(define tuple1 (pack a null))
(: Tuple3 U)
(define Tuple3 (Pair Word (Pair A (Pair Null Null))))
(: tuple3 (-> Word Tuple3))
(define (tuple3 w) (pack w (pack a (pack null null))))
(: tuple3-first (-> Word Word))
(define (tuple3-first w) (car (tuple3 w)))
