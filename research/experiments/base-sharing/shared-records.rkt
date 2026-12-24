#lang pre-pie

;; These are ordinary existing surface macros. Each splits two levels.
;; The fixed motive can be large or small.
(define-syntax-rule (with3/fixed schema value (a b c) R body)
  (split (ann value (Record schema)) (ignored R)
    ((a rest)
      (split rest (ignored-again R) ((b c) body)))))

;; The family M may depend on the input package, with small result type.
;; The inner motive uses the first field and neutral tail; no record eta.
(define-syntax-rule (with3/dependent schema value (a b c) M body)
  (split (ann value (Record schema)) (whole (M whole))
    ((a rest)
      (split rest (tail (M (ann (pack a tail) (Record schema))))
        ((b c) body)))))

;; Three-field, dependent algebraic structure; its type is large.
(record Idempotent
  ([Carrier : U]
   [step : (-> Carrier Carrier)]
   [idem : (Pi ([x : Carrier]) (Id Carrier (step (step x)) (step x)))]))

(: projected-law
  (Pi ([p : (Record Idempotent)])
    (Pi ([x : (get Idempotent p Carrier)])
      (Id (get Idempotent p Carrier)
          ((get Idempotent p step) ((get Idempotent p step) x))
          ((get Idempotent p step) x)))))
(define (projected-law p) (get Idempotent p idem))

;; A named small-valued family contains the result type only once.
(: LawAt (-> (Record Idempotent) U))
(define (LawAt p)
  (Pi ([x : (get Idempotent p Carrier)])
    (Id (get Idempotent p Carrier)
        ((get Idempotent p step) ((get Idempotent p step) x))
        ((get Idempotent p step) x))))

(: shared-law (Pi ([p : (Record Idempotent)]) (LawAt p)))
(define (shared-law p)
  (with3/dependent Idempotent p (A step law) LawAt law))

;; Repacking is a computation, not a new definitional eta rule.
(: copy-structure (-> (Record Idempotent) (Record Idempotent)))
(define (copy-structure p)
  (with3/fixed Idempotent p (A step law) (Record Idempotent)
    (make-record/named Idempotent [Carrier A] [step step] [idem law])))

(: E U)
(define E (Pair Word Word))
(: dup (-> E E))
(define (dup p) (pack (car p) (car p)))
(: dup-structure (Record Idempotent))
(define dup-structure
  (make-record/named Idempotent
    [idem (lambda (p) (refl E (dup p)))]
    [step dup]
    [Carrier E]))
(: check-dup
  (Pi ([x : Word] [y : Word])
    (Id E (dup (dup (pack x y))) (dup (pack x y)))))
(define (check-dup x y) (shared-law dup-structure (pack x y)))

;; Same generic macro, different schema; witness depends on two earlier fields.
(record Marked
  ([Carrier : U]
   [value : Carrier]
   [witness : (Id Carrier value value)]))
(: MarkProof (-> (Record Marked) U))
(define (MarkProof p)
  (Id (get Marked p Carrier) (get Marked p value) (get Marked p value)))
(: lemma (Pi ([p : (Record Marked)]) (MarkProof p)))
(define (lemma p)
  (with3/dependent Marked p (A x proof) MarkProof proof))

;; Hygiene: a generated name ought not shadow the outer variable of this name.
(: pick-outer (Pi ([ignored : Word] [rest : Word] [p : (Record Marked)]) (Pair Word Word)))
(define (pick-outer ignored rest p)
  (with3/fixed Marked p (A x proof) (Pair Word Word) (pack ignored rest)))

(: check-pick (Pi ([n : Word] [m : Word]) (Id (Pair Word Word)
  (pick-outer n m (make-record Marked Word m (refl Word m))) (pack n m))))
(define (check-pick n m) (refl (Pair Word Word) (pack n m)))
(provide E dup dup-structure shared-law LawAt)

;; Even small structural packages have no definitional eta; an explicit
;; dependent split proves the pointwise identity path instead.
(record Triple ([a : Word] [b : Word] [c : Word]))
(: repack (-> (Record Triple) (Record Triple)))
(define (repack p)
  (with3/fixed Triple p (a b c) (Record Triple)
    (make-record Triple a b c)))
(: RepackPath (-> (Record Triple) U))
(define (RepackPath p) (Id (Record Triple) (repack p) p))
(: repack-path (Pi ([p : (Record Triple)]) (RepackPath p)))
(define (repack-path p)
  (with3/dependent Triple p (a b c) RepackPath
    (refl (Record Triple) (make-record Triple a b c))))
