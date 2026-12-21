(: Prop (Pi ([A : U]) U))
(define (Prop A)
  (Pi ([x : A] [y : A]) (Id A x y)))

(: Set (Pi ([A : U]) U))
(define (Set A)
  (Pi ([x : A] [y : A]) (Prop (Id A x y))))

(: sym (Pi ([A : U] [x : A] [y : A] [e : (Id A x y)]) (Id A y x)))
(define (sym A x y e)
  (J e (z q (Id A z x)) refl))

(: trans (Pi ([A : U] [x : A] [y : A] [z : A] [e : (Id A x y)] [k : (Id A y z)]) (Id A x z)))
(define (trans A x y z e k)
  (J k (w q (Id A x w)) e))

(: move (Pi ([A : U] [P : (-> A U)] [x : A] [y : A] [e : (Id A x y)] [p : (P x)]) (P y)))
(define (move A P x y e p)
  (J e (z q (P z)) p))

(: Sub (Pi ([A : U] [P : (-> A U)]) U))
(define (Sub A P)
  (Sigma ([x : A]) (P x)))

(: sub-path (Pi ([A : U] [P : (-> A U)] [h : (Pi ([x : A]) (Prop (P x)))] [u : (Sub A P)] [v : (Sub A P)] [e : (Id A (car u) (car v))]) (Id (Sub A P) u v)))
(define (sub-path A P h u v e)
  ((split u (z (-> (Id A (car z) (car v)) (Id (Sub A P) z v)))
    ((x p)
     (split v (z (-> (Id A x (car z)) (Id (Sub A P) (pack x p) z)))
       ((y q)
        (lambda (k)
          ((J k (z r (Pi ([w : (P z)]) (Id (Sub A P) (pack x p) (pack z w))))
               (lambda (w)
                 (J (h x p w) (b s (Id (Sub A P) (pack x p) (pack x b))) refl)))
           q))))))
   e))

; Truncation is an explicit local parameter telescope, never implemented here.

(: ind (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [P : (-> (T A) U)] [h : (Pi ([x : (T A)]) (Prop (P x)))] [f : (Pi ([a : A]) (P (box A a)))] [z : (T A)]) (P z)))
(define (ind T box sq rec A P h f z)
  (rec A (P z) (h z)
       (lambda (a) (move (T A) P (box A a) z (sq A (box A a) z) (f a))) z))

(: ind-beta (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [P : (-> (T A) U)] [h : (Pi ([x : (T A)]) (Prop (P x)))] [f : (Pi ([a : A]) (P (box A a)))] [a : A]) (Id (P (box A a)) (ind T box sq rec A P h f (box A a)) (f a))))
(define (ind-beta T box sq rec A P h f a)
  (h (box A a) (ind T box sq rec A P h f (box A a)) (f a)))

(: RefineT (Pi ([T : (-> U U)] [A : U] [P : (-> A U)]) U))
(define (RefineT T A P)
  (Sub A (lambda (x) (T (P x)))))

(: ref-intro (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [A : U] [P : (-> A U)] [x : A] [p : (P x)]) (RefineT T A P)))
(define (ref-intro T box A P x p)
  (pack x (box (P x) p)))

(: ref-incl (Pi ([T : (-> U U)] [A : U] [P : (-> A U)] [u : (RefineT T A P)]) A))
(define (ref-incl T A P u)
  (car u))

(: ref-path (Pi ([T : (-> U U)] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [A : U] [P : (-> A U)] [u : (RefineT T A P)] [v : (RefineT T A P)] [e : (Id A (car u) (car v))]) (Id (RefineT T A P) u v)))
(define (ref-path T sq A P u v e)
  (sub-path A (lambda (x) (T (P x))) (lambda (x) (sq (P x))) u v e))

(: Exists (Pi ([T : (-> U U)] [A : U] [P : (-> A U)]) U))
(define (Exists T A P)
  (T (Sub A P)))

(: exists-intro (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [A : U] [P : (-> A U)] [x : A] [p : (P x)]) (Exists T A P)))
(define (exists-intro T box A P x p)
  (box (Sub A P) (pack x p)))

(: exists-elim (Pi ([T : (-> U U)] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [P : (-> A U)] [C : U] [h : (Prop C)] [k : (Pi ([x : A]) (-> (P x) C))] [z : (Exists T A P)]) C))
(define (exists-elim T rec A P C h k z)
  (rec (Sub A P) C h (lambda (u) (k (car u) (cdr u))) z))

(: Fib (Pi ([A : U] [B : U] [f : (-> A B)] [y : B]) U))
(define (Fib A B f y)
  (Sub A (lambda (x) (Id B (f x) y))))

(: Img (Pi ([T : (-> U U)] [A : U] [B : U] [f : (-> A B)]) U))
(define (Img T A B f)
  (RefineT T B (Fib A B f)))

(: class (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [A : U] [B : U] [f : (-> A B)] [x : A]) (Img T A B f)))
(define (class T box A B f x)
  (ref-intro T box B (Fib A B f) (f x) (pack x refl)))

(: incl (Pi ([T : (-> U U)] [A : U] [B : U] [f : (-> A B)] [u : (Img T A B f)]) B))
(define (incl T A B f u)
  (car u))

(: factor (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [A : U] [B : U] [f : (-> A B)] [x : A]) (Id B (incl T A B f (class T box A B f x)) (f x))))
(define (factor T box A B f x)
  refl)

(: cover (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [u : (Img T A B f)]) (T (Fib A (Img T A B f) (class T box A B f) u))))
(define (cover T box sq rec A B f u)
  (rec (Fib A B f (car u))
       (T (Fib A (Img T A B f) (class T box A B f) u))
       (sq (Fib A (Img T A B f) (class T box A B f) u))
       (lambda (w)
         (box (Fib A (Img T A B f) (class T box A B f) u)
              (pack (car w)
                    (ref-path T sq B (Fib A B f)
                              (class T box A B f (car w)) u (cdr w)))))
       (cdr u)))

(: Respects (Pi ([A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)]) U))
(define (Respects A B f C g)
  (Pi ([x : A] [y : A]) (-> (Id B (f x) (f y)) (Id C (g x) (g y)))))

(: Candidate (Pi ([A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [y : B] [z : C]) U))
(define (Candidate A B f C g y z)
  (Sigma ([w : (Fib A B f y)]) (Id C (g (car w)) z)))

(: Output (Pi ([T : (-> U U)] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [y : B]) U))
(define (Output T A B f C g y)
  (Sub C (lambda (z) (T (Candidate A B f C g y z)))))

(: output-eq (Pi ([T : (-> U U)] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [hc : (Set C)] [ok : (Respects A B f C g)] [y : B] [z : C] [zp : C] [p : (T (Candidate A B f C g y z))] [q : (T (Candidate A B f C g y zp))]) (Id C z zp)))
(define (output-eq T rec A B f C g hc ok y z zp p q)
  (rec (Candidate A B f C g y z) (Id C z zp) (hc z zp)
       (lambda (s)
         (rec (Candidate A B f C g y zp) (Id C z zp) (hc z zp)
              (lambda (t)
                (trans C z (g (car (car s))) zp
                  (sym C (g (car (car s))) z (cdr s))
                  (trans C (g (car (car s))) (g (car (car t))) zp
                    (ok (car (car s)) (car (car t))
                        (trans B (f (car (car s))) y (f (car (car t)))
                          (cdr (car s)) (sym B (f (car (car t))) y (cdr (car t)))))
                    (cdr t))))
              q))
       p))

(: output-prop (Pi ([T : (-> U U)] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [hc : (Set C)] [ok : (Respects A B f C g)] [y : B] [s : (Output T A B f C g y)] [t : (Output T A B f C g y)]) (Id (Output T A B f C g y) s t)))
(define (output-prop T sq rec A B f C g hc ok y s t)
  (sub-path C (lambda (z) (T (Candidate A B f C g y z)))
             (lambda (z) (sq (Candidate A B f C g y z))) s t
             (output-eq T rec A B f C g hc ok y (car s) (car t) (cdr s) (cdr t))))

(: output (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [hc : (Set C)] [ok : (Respects A B f C g)] [u : (Img T A B f)]) (Output T A B f C g (car u))))
(define (output T box sq rec A B f C g hc ok u)
  (rec (Fib A B f (car u)) (Output T A B f C g (car u))
       (output-prop T sq rec A B f C g hc ok (car u))
       (lambda (w)
         (pack (g (car w))
           (box (Candidate A B f C g (car u) (g (car w))) (pack w refl))))
       (cdr u)))

(: descend (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [hc : (Set C)] [ok : (Respects A B f C g)] [u : (Img T A B f)]) C))
(define (descend T box sq rec A B f C g hc ok u)
  (car (output T box sq rec A B f C g hc ok u)))

(: descend-beta (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [g : (-> A C)] [hc : (Set C)] [ok : (Respects A B f C g)] [x : A]) (Id C (descend T box sq rec A B f C g hc ok (class T box A B f x)) (g x))))
(define (descend-beta T box sq rec A B f C g hc ok x)
  (J (output-prop T sq rec A B f C g hc ok (f x)
          (output T box sq rec A B f C g hc ok (class T box A B f x))
          (pack (g x) (box (Candidate A B f C g (f x) (g x)) (pack (pack x refl) refl))))
       (z e (Id C (descend T box sq rec A B f C g hc ok (class T box A B f x)) (car z)))
       refl))

(: descend-unique (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))] [A : U] [B : U] [f : (-> A B)] [C : U] [hc : (Set C)] [g : (-> (Img T A B f) C)] [h : (-> (Img T A B f) C)] [eq : (Pi ([x : A]) (Id C (g (class T box A B f x)) (h (class T box A B f x))))] [u : (Img T A B f)]) (Id C (g u) (h u))))
(define (descend-unique T box sq rec A B f C hc g h eq u)
  (rec (Fib A (Img T A B f) (class T box A B f) u)
       (Id C (g u) (h u)) (hc (g u) (h u))
       (lambda (w) (J (cdr w) (z e (Id C (g z) (h z))) (eq (car w))))
       (cover T box sq rec A B f u)))

; An actual proposition with an ordinary representation; no fake isProp Word.
(: Endo U)
(define Endo (-> Word Word))
(: identity-word Endo)
(define identity-word (lambda (w) w))
(: One U)
(define One (Sub Endo (lambda (f) (Id Endo identity-word f))))
(: one One)
(define one (pack identity-word refl))
(: one-center (Pi ([u : One]) (Id One one u)))
(define (one-center u) (split u (z (Id One one z)) ((f e) (J e (g p (Id One one (pack g p))) refl))))
(: one-prop (Prop One))
(define (one-prop x y) (trans One x one y (sym One one x (one-center x)) (one-center y)))
(: example-stuck (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))]) Endo))
(define (example-stuck T box rec) (car (rec One One one-prop (lambda (x) one) (box One one))))
(: example-proof (Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))] [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))]) (Id Endo (example-stuck T box rec) identity-word)))
(define (example-proof T box rec) (J (one-prop (rec One One one-prop (lambda (x) one) (box One one)) one) (z p (Id Endo (example-stuck T box rec) (car z))) refl))
