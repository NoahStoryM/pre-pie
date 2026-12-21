; Ordinary terms in the existing Pi/Sigma/Id language. No new syntax.
(: HProp (-> U U))
(define (HProp X) (Pi ([p : X] [q : X]) (Id X p q)))

(: Rep (Pi ([A : U]) (-> (-> A U) U)))
(define (Rep A P) (Sigma ([x : A]) (P x)))

(: put (Pi ([A : U] [P : (-> A U)] [x : A]) (-> (P x) (Rep A P))))
(define (put A P x p) (pack x p))
(: inc (Pi ([A : U] [P : (-> A U)]) (-> (Rep A P) A)))
(define (inc A P r) (car r))

(: same-value
  (Pi ([A : U] [P : (-> A U)] [x : A] [p : (P x)] [q : (P x)])
      (-> (Id (P x) p q) (Id (Rep A P) (put A P x p) (put A P x q)))))
(define (same-value A P x p q e)
  (J e (z r (Id (Rep A P) (put A P x p) (put A P x z))) refl))

(: fiber-path
  (Pi ([A : U] [P : (-> A U)] [h : (Pi ([x : A]) (HProp (P x)))]
       [x : A] [p : (P x)] [y : A] [q : (P y)])
      (-> (Id A x y) (Id (Rep A P) (put A P x p) (put A P y q)))))
(define (fiber-path A P h x p y q e)
  ((J e (z r (Pi ([w : (P z)])
              (Id (Rep A P) (put A P x p) (put A P z w))))
        (lambda (w) (same-value A P x p w (h x p w))))
   q))

(: inj
  (Pi ([A : U] [P : (-> A U)] [h : (Pi ([x : A]) (HProp (P x)))]
       [r : (Rep A P)] [s : (Rep A P)])
      (-> (Id A (inc A P r) (inc A P s)) (Id (Rep A P) r s))))
(define (inj A P h r s)
  (split r (v (-> (Id A (inc A P v) (inc A P s)) (Id (Rep A P) v s)))
    ((x p)
     (split s (w (-> (Id A x (inc A P w)) (Id (Rep A P) (put A P x p) w)))
       ((y q) (lambda (e) (fiber-path A P h x p y q e)))))))

; Large package of a small carrier and checked operations.
; Membership retrieval is deliberately absent from the interface.
(: Endo U)
(define Endo (-> Word Word))
(: choose Endo)
(define choose (lambda (w) w))
(: One U)
(define One (Sigma ([f : Endo]) (Id Endo choose f)))
(: star One)
(define star (pack choose refl))

(: center (Pi ([t : One]) (Id One star t)))
(define (center t)
  (split t (u (Id One star u))
    ((f e) (J e (g r (Id One star (pack g r))) refl))))
(: one-is-prop (HProp One))
(define (one-is-prop p q)
  (J (center q) (t r (Id One p t))
    (J (center p) (t r (Id One t star)) refl)))
(: P (-> Word U))
(define (P w) One)
(: p-is-prop (Pi ([w : Word]) (HProp (P w))))
(define (p-is-prop w) one-is-prop)

(: Seal
  (Sigma ([T : U] [make : (Pi ([x : Word]) (-> (P x) T))] [view : (-> T Word)])
    (Pair
      (Pi ([r : T] [s : T]) (-> (Id Word (view r) (view s)) (Id T r s)))
      (Pi ([x : Word] [p : (P x)]) (Id Word (view (make x p)) x)))))
(define-opaque Seal
  (pack (Rep Word P)
    (pack (put Word P)
      (pack (inc Word P)
        (pack (inj Word P p-is-prop) (lambda (x p) refl))))))
(: T U)
(define T (car Seal))
(: make-T (Pi ([x : Word]) (-> (P x) T)))
(define make-T (car (cdr Seal)))
(: view-T (-> T Word))
(define view-T (car (cdr (cdr Seal))))
(: inj-T (Pi ([r : T] [s : T]) (-> (Id Word (view-T r) (view-T s)) (Id T r s))))
(define inj-T (car (cdr (cdr (cdr Seal)))))
(: law-T (Pi ([x : Word] [p : (P x)]) (Id Word (view-T (make-T x p)) x)))
(define law-T (cdr (cdr (cdr (cdr Seal)))))

(: same-hidden (Pi ([x : Word] [p : (P x)] [q : (P x)])
  (Id T (make-T x p) (make-T x q))))
(define (same-hidden x p q)
  (inj-T (make-T x p) (make-T x q)
    (J (J (law-T x q) (z e (Id Word z (view-T (make-T x q)))) refl)
      (z e (Id Word (view-T (make-T x p)) z)) (law-T x p))))

; A second pointwise-irrelevant constraint on the first abstract carrier.
(: Q (-> T U))
(define (Q t) One)
(: q-is-prop (Pi ([t : T]) (HProp (Q t))))
(define (q-is-prop t) one-is-prop)
(: TT U)
(define TT (Rep T Q))
(: view-TT (-> TT Word))
(define (view-TT z) (view-T (inc T Q z)))
(: inj-TT
  (Pi ([r : TT] [s : TT])
    (-> (Id Word (view-TT r) (view-TT s)) (Id TT r s))))
(define (inj-TT r s e)
  (inj T Q q-is-prop r s (inj-T (inc T Q r) (inc T Q s) e)))

; A fuller interface may deliberately expose a membership certificate.
; Together with law-T-like beta and injectivity this specifies the
; intended image even for clients who do not trust a representation.
(: Full
  (Sigma ([R : U] [make : (Pi ([x : Word]) (-> (P x) R))] [view : (-> R Word)])
    (Sigma ([member : (Pi ([r : R]) (P (view r)))])
      (Pair
        (Pi ([r : R] [s : R]) (-> (Id Word (view r) (view s)) (Id R r s)))
        (Pi ([x : Word] [p : (P x)]) (Id Word (view (make x p)) x))))))
(define-opaque Full
  (pack (Rep Word P)
    (pack (put Word P)
      (pack (inc Word P)
        (pack (lambda (r) (cdr r))
          (pack (inj Word P p-is-prop) (lambda (x p) refl)))))))
(: FullT U)
(define FullT (car Full))
(: full-view (-> FullT Word))
(define full-view (car (cdr (cdr Full))))
(: full-member (Pi ([r : FullT]) (P (full-view r))))
(define full-member (car (cdr (cdr (cdr Full)))))

; Here QD actually depends on the public observation of t rather than
; inspecting any hidden evidence. Its center is pack(view-T(t),refl).
(: QD (-> T U))
(define (QD t) (Sigma ([w : Word]) (Id Word (view-T t) w)))
(: center-D (Pi ([t : T] [d : (QD t)])
              (Id (QD t) (pack (view-T t) refl) d)))
(define (center-D t d)
  (split d (z (Id (QD t) (pack (view-T t) refl) z))
    ((w e) (J e (y p (Id (QD t) (pack (view-T t) refl) (pack y p))) refl))))
(: QD-is-prop (Pi ([t : T]) (HProp (QD t))))
(define (QD-is-prop t d e)
  (J (center-D t e) (z p (Id (QD t) d z))
    (J (center-D t d) (z p (Id (QD t) z (pack (view-T t) refl))) refl)))
(: TD U)
(define TD (Rep T QD))
(: view-TD (-> TD Word))
(define (view-TD d) (view-T (inc T QD d)))
(: inj-TD
  (Pi ([r : TD] [s : TD])
    (-> (Id Word (view-TD r) (view-TD s)) (Id TD r s))))
(define (inj-TD r s e)
  (inj T QD QD-is-prop r s (inj-T (inc T QD r) (inc T QD s) e)))

; Strong embedding criterion: every homotopy fiber is a proposition.
(: Fiber (Pi ([A : U] [P : (-> A U)]) (-> A U)))
(define (Fiber A P x) (Sigma ([r : (Rep A P)]) (Id A (inc A P r) x)))
(: member-to-fiber (Pi ([A : U] [P : (-> A U)] [x : A])
  (-> (P x) (Fiber A P x))))
(define (member-to-fiber A P x p) (pack (put A P x p) refl))
(: fiber-to-member (Pi ([A : U] [P : (-> A U)] [x : A])
  (-> (Fiber A P x) (P x))))
(define (fiber-to-member A P x t)
  (split t (z (P x)) ((r e) (J e (y q (P y)) (cdr r)))))

(: fiber-center
  (Pi ([A : U] [P : (-> A U)] [h : (Pi ([z : A]) (HProp (P z)))]
       [x : A] [p : (P x)] [t : (Fiber A P x)])
    (Id (Fiber A P x) (member-to-fiber A P x p) t)))
(define (fiber-center A P h x p t)
  (split t (d (Id (Fiber A P x) (member-to-fiber A P x p) d))
    ((r e)
     ((split r
        (s (Pi ([eq : (Id A (inc A P s) x)])
             (Id (Fiber A P x) (member-to-fiber A P x p) (pack s eq))))
        ((z u) (lambda (eq)
          ((J eq
             (y v (Pi ([w : (P y)])
                    (Id (Fiber A P y) (member-to-fiber A P y w)
                        (pack (put A P z u) v))))
             (lambda (w)
               (J (h z w u) (a b (Id (Fiber A P z)
                  (member-to-fiber A P z w) (member-to-fiber A P z a))) refl)))
           p))))
      e))))
(: fiber-is-prop
  (Pi ([A : U] [P : (-> A U)] [h : (Pi ([z : A]) (HProp (P z)))] [x : A])
    (HProp (Fiber A P x))))
(define (fiber-is-prop A P h x r s)
  (J (fiber-center A P h x (fiber-to-member A P x r) s)
    (t v (Id (Fiber A P x) r t))
    (J (fiber-center A P h x (fiber-to-member A P x r) r)
      (t v (Id (Fiber A P x) t (member-to-fiber A P x (fiber-to-member A P x r)))) refl)))

; If all evidence projections were injective, every small type would
; be a proposition. This checks the implication, not its premise.
(: would-imply-global-irrelevance
 (Pi ([B : U] [inject :
       (Pi ([r : (Pair Endo B)] [s : (Pair Endo B)])
           (-> (Id Endo (car r) (car s)) (Id (Pair Endo B) r s)))])
   (HProp B)))
(define (would-imply-global-irrelevance B inject p q)
  (J (inject (pack choose p) (pack choose q) refl)
     (r e (Id B p (cdr r))) refl))
