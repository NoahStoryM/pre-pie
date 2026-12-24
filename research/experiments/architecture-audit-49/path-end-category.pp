; Mixed dependent path × endomorphism category (append to frozen category.pp).
(: PathEndArr (Pi ([O : U] [X : U]) (-> O O U)))
(define (PathEndArr O X A B)
  (Pair (Id O A B) (-> X X)))
(: PathEndEq
   (Pi ([O : U] [X : U] [A : O] [B : O])
     (-> (PathEndArr O X A B) (PathEndArr O X A B) U)))
(define (PathEndEq O X A B f g)
  (PtEq X X (cdr f) (cdr g)))
(: PathEndId
   (Pi ([O : U] [X : U] [A : O]) (PathEndArr O X A A)))
(define (PathEndId O X A)
  (pack refl (lambda (x) x)))
(: PathEndComp
   (Pi ([O : U] [X : U] [A : O] [B : O] [C : O])
     (-> (PathEndArr O X B C) (PathEndArr O X A B)
         (PathEndArr O X A C))))
(define (PathEndComp O X A B C g f)
  (pack (trans O A B C (car f) (car g))
        (lambda (x) ((cdr g) ((cdr f) x)))))
(: PathEndLaws (Pi ([O : U] [X : U])
       (CategoryLaws O (PathEndArr O X) (PathEndEq O X)
                     (PathEndId O X) (PathEndComp O X))))
(define (PathEndLaws O X)
  (pack
   (lambda (A B)
     (pack
      (lambda (f x) refl)
      (pack
       (lambda (f g p x) (sym X ((cdr f) x) ((cdr g) x) (p x)))
       (lambda (f g h p q x)
         (trans X ((cdr f) x) ((cdr g) x) ((cdr h) x) (p x) (q x))))))
   (pack
    (lambda (A B C g g2 f f2 pg pf x)
      (trans X ((cdr g) ((cdr f) x)) ((cdr g2) ((cdr f) x))
               ((cdr g2) ((cdr f2) x))
               (pg ((cdr f) x))
               (cong X X (cdr g2) ((cdr f) x) ((cdr f2) x) (pf x))))
    (pack
     (lambda (A B f x) refl)
     (pack (lambda (A B f x) refl)
           (lambda (A B C D h g f x) refl))))))
(: PathEndCategory
   (Pi ([O : U] [X : U])
     (Sigma ([Obj : U] [H : (-> Obj Obj U)]
             [Eq : (Pi ([A : Obj] [B : Obj]) (-> (H A B) (H A B) U))]
             [unit : (Pi ([A : Obj]) (H A A))]
             [comp : (Pi ([A : Obj] [B : Obj] [C : Obj])
                          (-> (H B C) (H A B) (H A C)))])
       (CategoryLaws Obj H Eq unit comp))))
(define (PathEndCategory O X)
  (pack O (pack (PathEndArr O X) (pack (PathEndEq O X)
     (pack (PathEndId O X) (pack (PathEndComp O X) (PathEndLaws O X)))))))
(: Selector U)
(define Selector (-> Word Word Word))
(: LeftSelector Selector)
(define (LeftSelector a b) a)
(: RightSelector Selector)
(define (RightSelector a b) b)
(: MixedExample
     (Sigma ([Obj : U] [H : (-> Obj Obj U)]
             [Eq : (Pi ([A : Obj] [B : Obj]) (-> (H A B) (H A B) U))]
             [unit : (Pi ([A : Obj]) (H A A))]
             [comp : (Pi ([A : Obj] [B : Obj] [C : Obj])
                          (-> (H B C) (H A B) (H A C)))])
       (CategoryLaws Obj H Eq unit comp)))
(define MixedExample (PathEndCategory Selector TwoWord))
(: FlipLoop (PathEndArr Selector TwoWord LeftSelector LeftSelector))
(define FlipLoop (pack refl flip))
(: DupLoop (PathEndArr Selector TwoWord LeftSelector LeftSelector))
(define DupLoop (pack refl dup-left))
(: flip-dup-mixed (Pi ([x : Word] [y : Word])
   (Id TwoWord
     ((cdr (PathEndComp Selector TwoWord
             LeftSelector LeftSelector LeftSelector FlipLoop DupLoop)) (pack x y))
     (pack x x))))
(define (flip-dup-mixed x y) refl)
(: dup-flip-mixed (Pi ([x : Word] [y : Word])
   (Id TwoWord
     ((cdr (PathEndComp Selector TwoWord
             LeftSelector LeftSelector LeftSelector DupLoop FlipLoop)) (pack x y))
     (pack y y))))
(define (dup-flip-mixed x y) refl)
(: same-arrow-observations
   (Pi ([A : Selector] [B : Selector]
        [p : (Id Selector A B)] [q : (Id Selector A B)])
     (PathEndEq Selector TwoWord A B (pack p flip) (pack q flip))))
(define (same-arrow-observations A B p q x) refl)
