; Isolated category, Hom and diagonal-natural-transformation fixture.
(: PtEq (Pi ((X : U) (Y : U)) (-> (-> X Y) (-> X Y) U)))

(define (PtEq X Y f g) (Pi ((x : X)) (Id Y (f x) (g x))))

(: sym (Pi ((A : U) (a : A) (b : A)) (-> (Id A a b) (Id A b a))))

(define (sym A a b p) (J p (y q (Id A y a)) refl))

(: trans (Pi ((A : U) (a : A) (b : A) (c : A)) (-> (Id A a b) (Id A b c) (Id A a c))))

(define (trans A a b c p q) (J q (y r (Id A a y)) p))

(:
 cong
 (Pi ((A : U) (B : U) (f : (-> A B)) (a : A) (b : A)) (-> (Id A a b) (Id B (f a) (f b)))))

(define (cong A B f a b p) (J p (y q (Id B (f a) (f y))) refl))

(: SetoidLaws (Pi ((X : U)) (-> (-> X X U) U)))

(define (SetoidLaws X E)
  (Pair
   (Pi ((x : X)) (E x x))
   (Pair
    (Pi ((x : X) (y : X)) (-> (E x y) (E y x)))
    (Pi ((x : X) (y : X) (z : X)) (-> (E x y) (E y z) (E x z))))))

(: EndSetoid (Pi ((X : U)) (Sigma ((Y : U) (E : (-> Y Y U))) (SetoidLaws Y E))))

(define (EndSetoid X)
  (pack
   (-> X X)
   (pack
    (PtEq X X)
    (pack
     (lambda (f x) refl)
     (pack
      (lambda (f g p x) (sym X (f x) (g x) (p x)))
      (lambda (f g h p q x) (trans X (f x) (g x) (h x) (p x) (q x))))))))

(: Anchor U)

(define Anchor (-> Word Word))

(: anchor Anchor)

(define (anchor x) x)

(: Null U)

(define Null (Sigma ((x : Anchor)) (Id Anchor anchor x)))

(: null Null)

(define null (pack anchor refl))

(:
 CategoryLaws
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C)))))
  U))

(define (CategoryLaws O H E unit comp)
  (Pair
   (Pi ((A : O) (B : O)) (SetoidLaws (H A B) (E A B)))
   (Pair
    (Pi
     ((A : O)
      (B : O)
      (C : O)
      (g : (H B C))
      (g2 : (H B C))
      (f : (H A B))
      (f2 : (H A B))
      (pg : (E B C g g2))
      (pf : (E A B f f2)))
     (E A C (comp A B C g f) (comp A B C g2 f2)))
    (Pair
     (Pi ((A : O) (B : O) (f : (H A B))) (E A B (comp A B B (unit B) f) f))
     (Pair
      (Pi ((A : O) (B : O) (f : (H A B))) (E A B (comp A A B f (unit A)) f))
      (Pi
       ((A : O) (B : O) (C : O) (D : O) (h : (H C D)) (g : (H B C)) (f : (H A B)))
       (E A D (comp A B D (comp B C D h g) f) (comp A C D h (comp A B C g f)))))))))

(: EndArr (Pi ((X : U)) (-> Null Null U)))

(define (EndArr X A B) (-> X X))

(: EndEq (Pi ((X : U)) (-> Null Null (-> X X) (-> X X) U)))

(define (EndEq X A B f g) (PtEq X X f g))

(: EndId (Pi ((X : U) (A : Null)) (EndArr X A A)))

(define (EndId X A x) x)

(:
 EndComp
 (Pi
  ((X : U) (A : Null) (B : Null) (C : Null))
  (-> (EndArr X B C) (EndArr X A B) (EndArr X A C))))

(define (EndComp X A B C g f x) (g (f x)))

(:
 EndCategory
 (Pi
  ((X : U))
  (Sigma
   ((O : U)
    (H : (-> O O U))
    (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
    (unit : (Pi ((A : O)) (H A A)))
    (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C)))))
   (CategoryLaws O H E unit comp))))

(define (EndCategory X)
  (pack
   Null
   (pack
    (EndArr X)
    (pack
     (EndEq X)
     (pack
      (EndId X)
      (pack
       (EndComp X)
       (pack
        (lambda (A B) (cdr (cdr (EndSetoid X))))
        (pack
         (lambda (A B C g g2 f f2 pg pf x)
           (trans
            X
            (g (f x))
            (g2 (f x))
            (g2 (f2 x))
            (pg (f x))
            (cong X X g2 (f x) (f2 x) (pf x))))
         (pack
          (lambda (A B f x) refl)
          (pack (lambda (A B f x) refl) (lambda (A B C D h g f x) refl)))))))))))

(:
 FunctorLaws
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B))))))
  U))

(define (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1)
  (Pair
   (Pi
    ((A : O) (B : O) (f : (H A B)) (g : (H A B)) (p : (E A B f g)))
    (ED (F0 A) (F0 B) (F1 A B f) (F1 A B g)))
   (Pair
    (Pi ((A : O)) (ED (F0 A) (F0 A) (F1 A A (unit A)) (unitD (F0 A))))
    (Pi
     ((A : O) (B : O) (C : O) (g : (H B C)) (f : (H A B)))
     (ED
      (F0 A)
      (F0 C)
      (F1 A C (comp A B C g f))
      (compD (F0 A) (F0 B) (F0 C) (F1 B C g) (F1 A B f)))))))

(:
 EndIdentityFunctor
 (Pi
  ((X : U))
  (FunctorLaws
   Null
   (EndArr X)
   (EndEq X)
   (EndId X)
   (EndComp X)
   Null
   (EndArr X)
   (EndEq X)
   (EndId X)
   (EndComp X)
   (lambda (A) A)
   (lambda (A B f) f))))

(define (EndIdentityFunctor X)
  (pack (lambda (A B f g p) p) (pack (lambda (A x) refl) (lambda (A B C g f x) refl))))

(:
 EndConstantFunctor
 (Pi
  ((X : U))
  (FunctorLaws
   Null
   (EndArr X)
   (EndEq X)
   (EndId X)
   (EndComp X)
   Null
   (EndArr X)
   (EndEq X)
   (EndId X)
   (EndComp X)
   (lambda (A) null)
   (lambda (A B f x) x))))

(define (EndConstantFunctor X)
  (pack (lambda (A B f g p x) refl) (pack (lambda (A x) refl) (lambda (A B C g f x) refl))))

(:
 HomAct
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (laws : (CategoryLaws O H E unit comp))
   (A0 : O)
   (A : O)
   (B : O)
   (B0 : O)
   (i : (H A0 A))
   (j : (H B B0))
   (f : (H A B)))
  (H A0 B0)))

(define (HomAct O H E unit comp laws A0 A B B0 i j f) (comp A0 B B0 j (comp A0 A B f i)))

(:
 HomRespect
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (laws : (CategoryLaws O H E unit comp))
   (A0 : O)
   (A : O)
   (B : O)
   (B0 : O)
   (i : (H A0 A))
   (j : (H B B0))
   (f : (H A B))
   (f2 : (H A B))
   (p : (E A B f f2)))
  (E A0 B0 (comp A0 B B0 j (comp A0 A B f i)) (comp A0 B B0 j (comp A0 A B f2 i)))))

(define (HomRespect O H E unit comp laws A0 A B B0 i j f f2 p)
  ((car (cdr laws))
   A0
   B
   B0
   j
   j
   (comp A0 A B f i)
   (comp A0 A B f2 i)
   ((car ((car laws) B B0)) j)
   ((car (cdr laws)) A0 A B f f2 i i p ((car ((car laws) A0 A)) i))))

(:
 HomIdentity
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (laws : (CategoryLaws O H E unit comp))
   (A : O)
   (B : O)
   (f : (H A B)))
  (E A B (comp A B B (unit B) (comp A A B f (unit A))) f)))

(define (HomIdentity O H E unit comp laws A B f)
  ((cdr (cdr ((car laws) A B)))
   (comp A B B (unit B) (comp A A B f (unit A)))
   (comp A B B (unit B) f)
   f
   ((car (cdr laws))
    A
    B
    B
    (unit B)
    (unit B)
    (comp A A B f (unit A))
    f
    ((car ((car laws) B B)) (unit B))
    ((car (cdr (cdr (cdr laws)))) A B f))
   ((car (cdr (cdr laws))) A B f)))

(:
 HomComposition
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (laws : (CategoryLaws O H E unit comp))
   (Am : O)
   (A0 : O)
   (A : O)
   (B : O)
   (B0 : O)
   (Bm : O)
   (i2 : (H Am A0))
   (i : (H A0 A))
   (f : (H A B))
   (j : (H B B0))
   (j2 : (H B0 Bm)))
  (E
   Am
   Bm
   (comp Am B Bm (comp B B0 Bm j2 j) (comp Am A B f (comp Am A0 A i i2)))
   (comp Am B0 Bm j2 (comp Am A0 B0 (comp A0 B B0 j (comp A0 A B f i)) i2)))))

(define (HomComposition O H E unit comp laws Am A0 A B B0 Bm i2 i f j j2)
  ((cdr (cdr ((car laws) Am Bm)))
   (comp Am B Bm (comp B B0 Bm j2 j) (comp Am A B f (comp Am A0 A i i2)))
   (comp Am B0 Bm j2 (comp Am B B0 j (comp Am A B f (comp Am A0 A i i2))))
   (comp Am B0 Bm j2 (comp Am A0 B0 (comp A0 B B0 j (comp A0 A B f i)) i2))
   ((cdr (cdr (cdr (cdr laws)))) Am B B0 Bm j2 j (comp Am A B f (comp Am A0 A i i2)))
   ((cdr (cdr ((car laws) Am Bm)))
    (comp Am B0 Bm j2 (comp Am B B0 j (comp Am A B f (comp Am A0 A i i2))))
    (comp Am B0 Bm j2 (comp Am B B0 j (comp Am A0 B (comp A0 A B f i) i2)))
    (comp Am B0 Bm j2 (comp Am A0 B0 (comp A0 B B0 j (comp A0 A B f i)) i2))
    ((car (cdr laws))
     Am
     B0
     Bm
     j2
     j2
     (comp Am B B0 j (comp Am A B f (comp Am A0 A i i2)))
     (comp Am B B0 j (comp Am A0 B (comp A0 A B f i) i2))
     ((car ((car laws) B0 Bm)) j2)
     ((car (cdr laws))
      Am
      B
      B0
      j
      j
      (comp Am A B f (comp Am A0 A i i2))
      (comp Am A0 B (comp A0 A B f i) i2)
      ((car ((car laws) B B0)) j)
      ((car (cdr ((car laws) Am B)))
       (comp Am A0 B (comp A0 A B f i) i2)
       (comp Am A B f (comp Am A0 A i i2))
       ((cdr (cdr (cdr (cdr laws)))) Am A0 A B f i i2))))
    ((car (cdr laws))
     Am
     B0
     Bm
     j2
     j2
     (comp Am B B0 j (comp Am A0 B (comp A0 A B f i) i2))
     (comp Am A0 B0 (comp A0 B B0 j (comp A0 A B f i)) i2)
     ((car ((car laws) B0 Bm)) j2)
     ((car (cdr ((car laws) Am B0)))
      (comp Am A0 B0 (comp A0 B B0 j (comp A0 A B f i)) i2)
      (comp Am B B0 j (comp Am A0 B (comp A0 A B f i) i2))
      ((cdr (cdr (cdr (cdr laws)))) Am A0 B B0 j (comp A0 A B f i) i2))))))

(:
 ComponentLaw
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A)))))
  (Pi ((A : O) (B : O) (f : (H A B))) U)))

(define (ComponentLaw
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         alpha)
  (lambda (A B f)
    (ED
     (F0 A)
     (G0 B)
     (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (alpha A))
     (compD (F0 A) (F0 B) (G0 B) (alpha B) (F1 A B f)))))

(:
 Diagonal
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A)))))
  (Pi ((A : O) (B : O) (f : (H A B))) (HD (F0 A) (G0 B)))))

(define (Diagonal O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws alpha)
  (lambda (A B f) (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (alpha A))))

(:
 Components
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (d : (Pi ((A : O) (B : O) (f : (H A B))) (HD (F0 A) (G0 B)))))
  (Pi ((A : O)) (HD (F0 A) (G0 A)))))

(define (Components O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws d)
  (lambda (A) (d A A (unit A))))

(:
 ExtractNaturality
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (d : (Pi ((A : O) (B : O) (f : (H A B))) (HD (F0 A) (G0 B))))
   (left-law
    :
    (Pi
     ((A : O) (B : O) (f : (H A B)))
     (ED (F0 A) (G0 B) (d A B f) (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (d A A (unit A))))))
   (right-law
    :
    (Pi
     ((A : O) (B : O) (f : (H A B)))
     (ED (F0 A) (G0 B) (d A B f) (compD (F0 A) (F0 B) (G0 B) (d B B (unit B)) (F1 A B f)))))
   (A : O)
   (B : O)
   (f : (H A B)))
  (ED
   (F0 A)
   (G0 B)
   (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (d A A (unit A)))
   (compD (F0 A) (F0 B) (G0 B) (d B B (unit B)) (F1 A B f)))))

(define (ExtractNaturality
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         d
         left-law
         right-law
         A
         B
         f)
  ((cdr (cdr ((car dlaws) (F0 A) (G0 B))))
   (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (d A A (unit A)))
   (d A B f)
   (compD (F0 A) (F0 B) (G0 B) (d B B (unit B)) (F1 A B f))
   ((car (cdr ((car dlaws) (F0 A) (G0 B))))
    (d A B f)
    (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (d A A (unit A)))
    (left-law A B f))
   (right-law A B f)))

(:
 ComponentsAfterDiagonal
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A))))
   (A : O))
  (ED
   (F0 A)
   (G0 A)
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    G0
    G1
    Glaws
    alpha
    A
    A
    (unit A))
   (alpha A))))

(define (ComponentsAfterDiagonal
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         alpha
         A)
  ((cdr (cdr ((car dlaws) (F0 A) (G0 A))))
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    G0
    G1
    Glaws
    alpha
    A
    A
    (unit A))
   (compD (F0 A) (G0 A) (G0 A) (unitD (G0 A)) (alpha A))
   (alpha A)
   ((car (cdr dlaws))
    (F0 A)
    (G0 A)
    (G0 A)
    (G1 A A (unit A))
    (unitD (G0 A))
    (alpha A)
    (alpha A)
    ((car (cdr Glaws)) A)
    ((car ((car dlaws) (F0 A) (G0 A))) (alpha A)))
   ((car (cdr (cdr dlaws))) (F0 A) (G0 A) (alpha A))))

(:
 DiagonalAfterComponents
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (d : (Pi ((A : O) (B : O) (f : (H A B))) (HD (F0 A) (G0 B))))
   (left-law
    :
    (Pi
     ((A : O) (B : O) (f : (H A B)))
     (ED (F0 A) (G0 B) (d A B f) (compD (F0 A) (G0 A) (G0 B) (G1 A B f) (d A A (unit A))))))
   (A : O)
   (B : O)
   (f : (H A B)))
  (ED
   (F0 A)
   (G0 B)
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    G0
    G1
    Glaws
    (Components O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws d)
    A
    B
    f)
   (d A B f))))

(define (DiagonalAfterComponents
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         d
         left-law
         A
         B
         f)
  ((car (cdr ((car dlaws) (F0 A) (G0 B))))
   (d A B f)
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    G0
    G1
    Glaws
    (Components O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws d)
    A
    B
    f)
   (left-law A B f)))

(:
 DiagonalRespect
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A)))))
  (Pi
   ((A : O) (B : O) (f : (H A B)) (f2 : (H A B)) (p : (E A B f f2)))
   (ED
    (F0 A)
    (G0 B)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     A
     B
     f)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     A
     B
     f2)))))

(define (DiagonalRespect
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         alpha)
  (lambda (A B f f2 p)
    ((car (cdr dlaws))
     (F0 A)
     (G0 A)
     (G0 B)
     (G1 A B f)
     (G1 A B f2)
     (alpha A)
     (alpha A)
     ((car Glaws) A B f f2 p)
     ((car ((car dlaws) (F0 A) (G0 A))) (alpha A)))))

(:
 DiagonalLeft
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A))))
   (A : O)
   (B : O)
   (f : (H A B)))
  (ED
   (F0 A)
   (G0 B)
   (Diagonal O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws alpha A B f)
   (compD
    (F0 A)
    (G0 A)
    (G0 B)
    (G1 A B f)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     A
     A
     (unit A))))))

(define (DiagonalLeft
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         alpha
         A
         B
         f)
  ((car (cdr dlaws))
   (F0 A)
   (G0 A)
   (G0 B)
   (G1 A B f)
   (G1 A B f)
   (alpha A)
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    G0
    G1
    Glaws
    alpha
    A
    A
    (unit A))
   ((car ((car dlaws) (G0 A) (G0 B))) (G1 A B f))
   ((car (cdr ((car dlaws) (F0 A) (G0 A))))
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     A
     A
     (unit A))
    (alpha A)
    (ComponentsAfterDiagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     A))))

(:
 DiagonalRight
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (alpha : (Pi ((A : O)) (HD (F0 A) (G0 A))))
   (naturality
    :
    (Pi
     ((A : O) (B : O) (f : (H A B)))
     (ComponentLaw
      O
      H
      E
      unit
      comp
      OD
      HD
      ED
      unitD
      compD
      dlaws
      F0
      F1
      Flaws
      G0
      G1
      Glaws
      alpha
      A
      B
      f)))
   (A : O)
   (B : O)
   (f : (H A B)))
  (ED
   (F0 A)
   (G0 B)
   (Diagonal O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws alpha A B f)
   (compD
    (F0 A)
    (F0 B)
    (G0 B)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     B
     B
     (unit B))
    (F1 A B f)))))

(define (DiagonalRight
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         alpha
         naturality
         A
         B
         f)
  ((cdr (cdr ((car dlaws) (F0 A) (G0 B))))
   (Diagonal O H E unit comp OD HD ED unitD compD dlaws F0 F1 Flaws G0 G1 Glaws alpha A B f)
   (compD (F0 A) (F0 B) (G0 B) (alpha B) (F1 A B f))
   (compD
    (F0 A)
    (F0 B)
    (G0 B)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     B
     B
     (unit B))
    (F1 A B f))
   (naturality A B f)
   ((car (cdr dlaws))
    (F0 A)
    (F0 B)
    (G0 B)
    (alpha B)
    (Diagonal
     O
     H
     E
     unit
     comp
     OD
     HD
     ED
     unitD
     compD
     dlaws
     F0
     F1
     Flaws
     G0
     G1
     Glaws
     alpha
     B
     B
     (unit B))
    (F1 A B f)
    (F1 A B f)
    ((car (cdr ((car dlaws) (F0 B) (G0 B))))
     (Diagonal
      O
      H
      E
      unit
      comp
      OD
      HD
      ED
      unitD
      compD
      dlaws
      F0
      F1
      Flaws
      G0
      G1
      Glaws
      alpha
      B
      B
      (unit B))
     (alpha B)
     (ComponentsAfterDiagonal
      O
      H
      E
      unit
      comp
      OD
      HD
      ED
      unitD
      compD
      dlaws
      F0
      F1
      Flaws
      G0
      G1
      Glaws
      alpha
      B))
    ((car ((car dlaws) (F0 A) (F0 B))) (F1 A B f)))))

(:
 IdentityDiagonal
 (Pi
  ((O : U)
   (H : (-> O O U))
   (E : (Pi ((A : O) (B : O)) (-> (H A B) (H A B) U)))
   (unit : (Pi ((A : O)) (H A A)))
   (comp : (Pi ((A : O) (B : O) (C : O)) (-> (H B C) (H A B) (H A C))))
   (OD : U)
   (HD : (-> OD OD U))
   (ED : (Pi ((A : OD) (B : OD)) (-> (HD A B) (HD A B) U)))
   (unitD : (Pi ((A : OD)) (HD A A)))
   (compD : (Pi ((A : OD) (B : OD) (C : OD)) (-> (HD B C) (HD A B) (HD A C))))
   (dlaws : (CategoryLaws OD HD ED unitD compD))
   (F0 : (-> O OD))
   (F1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (F0 A) (F0 B)))))
   (Flaws : (FunctorLaws O H E unit comp OD HD ED unitD compD F0 F1))
   (G0 : (-> O OD))
   (G1 : (Pi ((A : O) (B : O)) (-> (H A B) (HD (G0 A) (G0 B)))))
   (Glaws : (FunctorLaws O H E unit comp OD HD ED unitD compD G0 G1))
   (A : O)
   (B : O)
   (f : (H A B)))
  (ED
   (F0 A)
   (F0 B)
   (Diagonal
    O
    H
    E
    unit
    comp
    OD
    HD
    ED
    unitD
    compD
    dlaws
    F0
    F1
    Flaws
    F0
    F1
    Flaws
    (lambda (A) (unitD (F0 A)))
    A
    B
    f)
   (F1 A B f))))

(define (IdentityDiagonal
         O
         H
         E
         unit
         comp
         OD
         HD
         ED
         unitD
         compD
         dlaws
         F0
         F1
         Flaws
         G0
         G1
         Glaws
         A
         B
         f)
  ((car (cdr (cdr (cdr dlaws)))) (F0 A) (F0 B) (F1 A B f)))

(: TwoWord U)

(define TwoWord (Pair Word Word))

(: flip (-> TwoWord TwoWord))

(define (flip p) (pack (cdr p) (car p)))

(: dup-left (-> TwoWord TwoWord))

(define (dup-left p) (pack (car p) (car p)))

(:
 flip-after-duplicate
 (Pi ((a : Word) (b : Word)) (Id TwoWord (flip (dup-left (pack a b))) (pack a a))))

(define (flip-after-duplicate a b) refl)

(:
 duplicate-after-flip
 (Pi ((a : Word) (b : Word)) (Id TwoWord (dup-left (flip (pack a b))) (pack b b))))

(define (duplicate-after-flip a b) refl)

(: FlipComponent (-> Null (-> TwoWord TwoWord)))

(define (FlipComponent a) flip)

(:
 FlipNaturality
 (Pi
  ((A : Null) (B : Null) (f : (EndArr TwoWord A B)))
  (PtEq
   TwoWord
   TwoWord
   (EndComp TwoWord null null null (EndId TwoWord null) (FlipComponent A))
   (EndComp TwoWord null null null (FlipComponent B) (EndId TwoWord null)))))

(define (FlipNaturality A B f p) refl)

(:
 flip-computation
 (Pi ((a : Word) (b : Word)) (Id TwoWord ((FlipComponent null) (pack a b)) (pack b a))))

(define (flip-computation a b) refl)

(: FlipDiagonal (-> TwoWord TwoWord))

(define FlipDiagonal
  (Diagonal
   Null
   (EndArr TwoWord)
   (EndEq TwoWord)
   (EndId TwoWord)
   (EndComp TwoWord)
   Null
   (EndArr TwoWord)
   (EndEq TwoWord)
   (EndId TwoWord)
   (EndComp TwoWord)
   (cdr (cdr (cdr (cdr (cdr (EndCategory TwoWord))))))
   (lambda (a) null)
   (lambda (a b f x) x)
   (EndConstantFunctor TwoWord)
   (lambda (a) null)
   (lambda (a b f x) x)
   (EndConstantFunctor TwoWord)
   FlipComponent
   null
   null
   dup-left))

(:
 FlipDiagonalCalculation
 (Pi ((a : Word) (b : Word)) (Id TwoWord (FlipDiagonal (pack a b)) (pack b a))))

(define (FlipDiagonalCalculation a b) refl)
