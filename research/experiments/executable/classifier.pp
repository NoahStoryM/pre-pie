; Exactly two designated closed selector inputs are exercised, not all terms of Select.
(: Label U)
(define Label (-> Word Word Word))
(: tag0 Label)
(define (tag0 x y) x)
(: tag1 Label)
(define (tag1 x y) y)
(: Select U)
(define Select (-> Label Label Label))
(: input0 Select)
(define (input0 x y) x)
(: input1 Select)
(define (input1 x y) y)

; Reference finite specification: swap the tagged results for the two inputs.
(: Spec (-> Select Label U))
(define (Spec x y) (Id Label (x tag1 tag0) y))

; (1) Direct calculation (no certificate needed to normalize).
(: direct (-> Select Label))
(define (direct x) (x tag1 tag0))
(: direct-0 Label)
(define direct-0 (direct input0))
(: direct-1 Label)
(define direct-1 (direct input1))

; (2) Derive the output from mere unique existence with LOCAL parameters.
(: IsProp (-> U U))
(define (IsProp A) (Pi ([x : A] [y : A]) (Id A x y)))
(: Answer (-> Select U))
(define (Answer x) (Sigma ([v : Label]) (Spec x v)))
(: answer (Pi ([x : Select]) (Answer x)))
(define (answer x) (pack (direct x) refl))
(: center (Pi ([x : Select] [v : (Answer x)]) (Id (Answer x) (answer x) v)))
(define (center x v)
  (split v (t (Id (Answer x) (answer x) t))
    ((y p) (J p (z q (Id (Answer x) (answer x) (pack z q))) refl))))
(: unique (Pi ([x : Select]) (IsProp (Answer x))))
(define (unique x v w)
  (J (center x w) (z p (Id (Answer x) v z))
    (J (center x v) (z p (Id (Answer x) z (answer x))) refl)))
(: mere (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))]
            [x : Select]) (T (Answer x))))
(define (mere T box x) (box (Answer x) (answer x)))

; Existential witness input comes separately: this path does NOT inspect box.
(: recover
  (Pi ([T : (-> U U)]
       [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]
       [x : Select]) (-> (T (Answer x)) (Answer x))))
(define (recover T rec x exists)
  (rec (Answer x) (Answer x) (unique x) (lambda (v) v) exists))
(: from-proof
  (Pi ([T : (-> U U)]
       [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]
       [x : Select]) (-> (T (Answer x)) Label)))
(define (from-proof T rec x exists) (car (recover T rec x exists)))
(: from-proof-correct
  (Pi ([T : (-> U U)]
       [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]
       [x : Select] [exists : (T (Answer x))]) (Spec x (from-proof T rec x exists))))
(define (from-proof-correct T rec x exists) (cdr (recover T rec x exists)))
(: neutral-0
  (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))]
       [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]) Label))
(define (neutral-0 T box rec)
  (from-proof T rec input0 (mere T box input0)))
(: neutral-1
  (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))]
       [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]) Label))
(define (neutral-1 T box rec)
  (from-proof T rec input1 (mere T box input1)))

; (3) Retain algorithm, separately check and seal correctness.
(: swap-select (-> Select Select))
(define (swap-select x u v) (x v u))
(: classify (-> Select Label))
(define (classify x) (swap-select x tag0 tag1))
(: correct (Pi ([x : Select]) (Spec x (classify x))))
(define-opaque correct (lambda (x) refl))
(: certified-0 Label)
(define certified-0 (classify input0))
(: certified-1 Label)
(define certified-1 (classify input1))
(: cert-0 (Spec input0 certified-0))
(define cert-0 (correct input0))
(: certified-pair (Pi ([x : Select]) (Answer x)))
(define (certified-pair x) (pack (classify x) (correct x)))
(: projected-certified-0 Label)
(define projected-certified-0 (car (certified-pair input0)))

; Closed counterexample: forcing the sealed proof blocks a Label observation.
(: forced-0 Label)
(define forced-0 (J (correct input0) (z q Label) tag1))
(: forced-correct (Id Label forced-0 tag1))
(define forced-correct
  (J (correct input0)
     (z q (Id Label (J q (u r Label) tag1) tag1))
     refl))
