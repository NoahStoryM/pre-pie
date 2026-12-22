; Transparent telescope, checked via stock Pre-Pie on expansion.
(record (Setoid X)
  ([eq : (-> X X U)]
   [laws : (SetoidLaws X eq)]))
(: ConcreteSetoid (Pi ([X : U]) (Record (Setoid (-> X X)))))
(define (ConcreteSetoid X)
  (make-record (Setoid (-> X X)) (PtEq X X) (cdr (cdr (EndSetoid X)))))

(record Category
  ([Ob : U]
   [Arr : (-> Ob Ob U)]
   [Eq : (Pi ([A : Ob] [B : Ob]) (-> (Arr A B) (Arr A B) U))]
   [identity : (Pi ([A : Ob]) (Arr A A))]
   [composition : (Pi ([A : Ob] [B : Ob] [C : Ob]) (-> (Arr B C) (Arr A B) (Arr A C)))]
   [laws : (CategoryLaws Ob Arr Eq identity composition)]))

; Reuse the entire certified implementation, not a declaration-shaped assumption.
(: EndRecord (Pi ([X : U]) (Record Category)))
(define (EndRecord X) (EndCategory X))

(record (Functor C D)
  ([object : (-> (get Category C Ob) (get Category D Ob))]
   [arrow : (Pi ([A : (get Category C Ob)] [B : (get Category C Ob)])
              (-> ((get Category C Arr) A B)
                  ((get Category D Arr) (object A) (object B))))]
   [laws : (FunctorLaws
            (get Category C Ob) (get Category C Arr) (get Category C Eq)
            (get Category C identity) (get Category C composition)
            (get Category D Ob) (get Category D Arr) (get Category D Eq)
            (get Category D identity) (get Category D composition)
            object arrow)]))

(: EndConstRecord (Pi ([X : U]) (Record (Functor (EndRecord X) (EndRecord X)))))
(define (EndConstRecord X)
  (make-record (Functor (EndRecord X) (EndRecord X))
               (lambda (A) null) (lambda (A B f x) x) (EndConstantFunctor X)))

(record (Nat C D F G)
  ([component : (Pi ([A : (get Category C Ob)])
                  ((get Category D Arr) ((get (Functor C D) F object) A)
                                        ((get (Functor C D) G object) A)))]
   [natural : (Pi ([A : (get Category C Ob)] [B : (get Category C Ob)]
                   [f : ((get Category C Arr) A B)])
                ((get Category D Eq)
                 ((get (Functor C D) F object) A)
                 ((get (Functor C D) G object) B)
                 ((get Category D composition)
                  ((get (Functor C D) F object) A) ((get (Functor C D) G object) A)
                  ((get (Functor C D) G object) B)
                  ((get (Functor C D) G arrow) A B f) (component A))
                 ((get Category D composition)
                  ((get (Functor C D) F object) A) ((get (Functor C D) F object) B)
                  ((get (Functor C D) G object) B)
                  (component B) ((get (Functor C D) F arrow) A B f))))]))

(: Cdemo (Record Category))
(define Cdemo (EndRecord TwoWord))
(: Fdemo (Record (Functor Cdemo Cdemo)))
(define Fdemo (EndConstRecord TwoWord))
(: Tdemo (Record (Nat Cdemo Cdemo Fdemo Fdemo)))
(define Tdemo (make-record (Nat Cdemo Cdemo Fdemo Fdemo) FlipComponent FlipNaturality))

(: NamedHom (-> TwoWord TwoWord))
(define NamedHom
  (HomAct (get Category Cdemo Ob) (get Category Cdemo Arr) (get Category Cdemo Eq)
          (get Category Cdemo identity) (get Category Cdemo composition)
          (get Category Cdemo laws) null null null null flip dup-left
          (lambda (p) p)))
(: NamedHomCalculation
   (Pi ([a : Word] [b : Word]) (Id TwoWord (NamedHom (pack a b)) (pack b b))))
(define (NamedHomCalculation a b) refl)

(: NamedDiagonal (-> TwoWord TwoWord))
(define NamedDiagonal
  (Diagonal (get Category Cdemo Ob) (get Category Cdemo Arr) (get Category Cdemo Eq)
            (get Category Cdemo identity) (get Category Cdemo composition)
            (get Category Cdemo Ob) (get Category Cdemo Arr) (get Category Cdemo Eq)
            (get Category Cdemo identity) (get Category Cdemo composition)
            (get Category Cdemo laws)
            (get (Functor Cdemo Cdemo) Fdemo object) (get (Functor Cdemo Cdemo) Fdemo arrow)
            (get (Functor Cdemo Cdemo) Fdemo laws)
            (get (Functor Cdemo Cdemo) Fdemo object) (get (Functor Cdemo Cdemo) Fdemo arrow)
            (get (Functor Cdemo Cdemo) Fdemo laws)
            (get (Nat Cdemo Cdemo Fdemo Fdemo) Tdemo component) null null dup-left))
(: NamedDiagonalMatchesStock
   (Pi ([p : TwoWord]) (Id TwoWord (NamedDiagonal p) (FlipDiagonal p))))
(define (NamedDiagonalMatchesStock p) refl)
