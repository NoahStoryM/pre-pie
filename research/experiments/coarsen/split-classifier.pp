; Split classifier experiment. No new forms.
(: Sym (Pi ([X : U] [a : X] [b : X]) (-> (Id X a b) (Id X b a))))
(define (Sym X a b e) (J e (z h (Id X z a)) refl))
(: Trans (Pi ([X : U] [a : X] [b : X] [d : X])
  (-> (Id X a b) (Id X b d) (Id X a d))))
(define (Trans X a b d e k) (J k (z h (Id X a z)) e))

(: Kernel (Pi ([A : U] [I : U]) (-> (-> A I) A A U)))
(define (Kernel A I c x y) (Id I (c x) (c y)))
; Refl, Sym and Trans at I witness the three relation laws.
(: Respects (Pi ([A : U] [I : U] [B : U]) (-> (-> A I) (-> A B) U)))
(define (Respects A I B c f)
  (Pi ([x : A] [y : A]) (-> (Kernel A I c x y) (Id B (f x) (f y)))))
(: EqOnClasses (Pi ([A : U] [I : U] [B : U]) (-> (-> A I) (-> I B) (-> I B) U)))
(define (EqOnClasses A I B c g h)
  (Pi ([x : A]) (Id B (g (c x)) (h (c x)))))
(: SplitCover (Pi ([A : U] [I : U]) (-> (-> A I) U)))
(define (SplitCover A I c)
  (Pi ([i : I]) (Sigma ([x : A]) (Id I (c x) i))))
(: cover (Pi ([A : U] [I : U] [c : (-> A I)] [s : (-> I A)])
  (-> (Pi ([i : I]) (Id I (c (s i)) i)) (SplitCover A I c))))
(define (cover A I c s beta i) (pack (s i) (beta i)))

(: descend (Pi ([A : U] [I : U] [B : U] [c : (-> A I)] [s : (-> I A)] [f : (-> A B)])
  (-> (Respects A I B c f) I B)))
(define (descend A I B c s f respects i) (f (s i)))

(: factor (Pi ([A : U] [I : U] [B : U] [c : (-> A I)] [s : (-> I A)]
  [beta : (Pi ([i : I]) (Id I (c (s i)) i))]
  [f : (-> A B)] [ok : (Respects A I B c f)] [x : A])
  (Id B (descend A I B c s f ok (c x)) (f x))))
(define (factor A I B c s beta f ok x) (ok (s (c x)) x (beta (c x))))

(: unique (Pi ([A : U] [I : U] [B : U] [c : (-> A I)] [s : (-> I A)]
  [beta : (Pi ([i : I]) (Id I (c (s i)) i))]
  [g : (-> I B)] [h : (-> I B)] [e : (EqOnClasses A I B c g h)] [i : I])
  (Id B (g i) (h i))))
(define (unique A I B c s beta g h e i)
  (J (beta i) (j p (Id B (g j) (h j))) (e (s i))))

(: factor-forces-respect
  (Pi ([A : U] [I : U] [B : U] [c : (-> A I)] [f : (-> A B)] [g : (-> I B)]
       [b : (Pi ([a : A]) (Id B (g (c a)) (f a)))])
    (Respects A I B c f)))
(define (factor-forces-respect A I B c f g b x y r)
  (Trans B (f x) (g (c x)) (f y)
    (Sym B (g (c x)) (f x) (b x))
    (Trans B (g (c x)) (g (c y)) (f y)
      (J r (z h (Id B (g (c x)) (g z))) refl) (b y))))

(: Label U)
(define Label (-> Word Word Word))
(: L Label)
(define (L x y) x)
(: R Label)
(define (R x y) y)
(: Data U)
(define Data (Pair Label Label))
(: classify (-> Data Label))
(define (classify x) (car x))
(: section (-> Label Data))
(define (section i) (pack i L))
(: section-beta (Pi ([i : Label]) (Id Label (classify (section i)) i)))
(define (section-beta i) refl)
(: Same (-> Data Data U))
(define Same (Kernel Data Label classify))

(: a Data)
(define a (pack L L))
(: b Data)
(define b (pack L R))
(: d Data)
(define d (pack R L))
(: same-ab (Same a b))
(define same-ab refl)
(: observe-ok (Respects Data Label Label classify classify))
(define (observe-ok x y p) p)

; Expose the split classifier's laws, not its chosen lift or carrier.
; Lawful elimination is nondependent and requires explicit respect.
(: Seal
  (Sigma ([Q : U] [q : (-> Data Q)]
          [down : (Pi ([B : U] [f : (-> Data B)])
                  (-> (Respects Data Label B classify f) Q B))])
    (Sigma ([sound : (Pi ([x : Data] [y : Data]) (-> (Same x y) (Id Q (q x) (q y))))]
            [effective : (Pi ([x : Data] [y : Data]) (-> (Id Q (q x) (q y)) (Same x y)))]
            [beta : (Pi ([B : U] [f : (-> Data B)] [ok : (Respects Data Label B classify f)] [x : Data])
                    (Id B (down B f ok (q x)) (f x)))])
      (Pi ([B : U] [g : (-> Q B)] [h : (-> Q B)]
           [e : (Pi ([x : Data]) (Id B (g (q x)) (h (q x))))] [v : Q])
        (Id B (g v) (h v))))))
(define-opaque Seal
  (pack Label (pack classify
    (pack (lambda (B f ok) (descend Data Label B classify section f ok))
       (pack (lambda (x y p) p) (pack (lambda (x y p) p)
          (pack (lambda (B f ok x) (factor Data Label B classify section section-beta f ok x))
                (lambda (B g h e v) (unique Data Label B classify section section-beta g h e v)))))))))
(: Quot U)
(define Quot (car Seal))
(: cls (-> Data Quot))
(define cls (car (cdr Seal)))
(: descend-Q (Pi ([B : U] [f : (-> Data B)])
  (-> (Respects Data Label B classify f) Quot B)))
(define descend-Q (car (cdr (cdr Seal))))
(: sound-Q (Pi ([x : Data] [y : Data]) (-> (Same x y) (Id Quot (cls x) (cls y)))))
(define sound-Q (car (cdr (cdr (cdr Seal)))))
(: effective-Q (Pi ([x : Data] [y : Data]) (-> (Id Quot (cls x) (cls y)) (Same x y))))
(define effective-Q (car (cdr (cdr (cdr (cdr Seal))))))
(: beta-Q (Pi ([B : U] [f : (-> Data B)] [ok : (Respects Data Label B classify f)] [x : Data])
  (Id B (descend-Q B f ok (cls x)) (f x))))
(define beta-Q (car (cdr (cdr (cdr (cdr (cdr Seal)))))))
(: unique-Q (Pi ([B : U] [g : (-> Quot B)] [h : (-> Quot B)]
  [e : (Pi ([x : Data]) (Id B (g (cls x)) (h (cls x))))] [v : Quot])
  (Id B (g v) (h v))))
(define unique-Q (cdr (cdr (cdr (cdr (cdr (cdr Seal)))))))
(: class-path (Id Quot (cls a) (cls b)))
(define class-path (sound-Q a b same-ab))
(: observe (-> Quot Label))
(define observe (descend-Q Label classify observe-ok))
(: observe-beta (Pi ([x : Data]) (Id Label (observe (cls x)) (classify x))))
(define observe-beta (beta-Q Label classify observe-ok))

; Composition of explicitly split classifiers needs no choice.
(: compose-cover
   (Pi ([A : U] [I : U] [K : U] [c : (-> A I)] [d : (-> I K)]
        [s : (-> I A)] [t : (-> K I)]
        [r : (Pi ([i : I]) (Id I (c (s i)) i))]
        [u : (Pi ([k : K]) (Id K (d (t k)) k))])
       (SplitCover A K (lambda (a) (d (c a))))))
(define (compose-cover A I K c d s t r u k)
  (pack (s (t k))
    (Trans K (d (c (s (t k)))) (d (t k)) k
      (J (r (t k)) (i h (Id K (d (c (s (t k)))) (d i))) refl)
      (u k))))

; Conditional only: the experiment does not postulate Word or Label isSet.
(: IsSet (-> U U))
(define (IsSet X)
  (Pi ([x : X] [y : X] [p : (Id X x y)] [q : (Id X x y)])
    (Id (Id X x y) p q)))
(: kernel-is-prop
  (Pi ([A : U] [I : U] [c : (-> A I)] [hs : (IsSet I)] [x : A] [y : A]
       [p : (Kernel A I c x y)] [q : (Kernel A I c x y)])
    (Id (Kernel A I c x y) p q)))
(define (kernel-is-prop A I c hs x y p q) (hs (c x) (c y) p q))
