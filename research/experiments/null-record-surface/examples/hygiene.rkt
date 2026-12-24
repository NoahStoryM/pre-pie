#lang pre-pie
(record Indexed ([A : U] [x : A] [F : (-> A U)]))
(: Selected (-> (Record Indexed) U))
(define (Selected r) ((get Indexed r F) (get Indexed r x)))
(: identity-at (Pi ([r : (Record Indexed)]) (-> (Selected r) (Selected r))))
(define (identity-at r)
  (with-record Indexed r ([F F] [A A] [x x]) (lambda (v) v)))
; Macro introduced binding must not capture caller's outer 'x'.
(define-syntax-rule (use-indexed p external)
  (with-record Indexed p ([F func] [A carrier] [x x]) : Word external))
(: pick-outer (-> (Record Indexed) Word Word))
(define (pick-outer p x) (use-indexed p x))
(: identity-example (Pi ([a : Word] [b : Word])
  (Id Word
      (identity-at (make-record/named Indexed [F (lambda (w) Word)] [A Word] [x a]) b)
      b)))
(define (identity-example a b) (refl Word b))
(: pick-example (Pi ([a : Word] [b : Word])
  (Id Word (pick-outer (make-record Indexed Word a (lambda (w) Word)) b) b)))
(define (pick-example a b) (refl Word b))

; Result formation can be large even when it cannot be a resident of U.
(: select (-> (Record Indexed) U))
(define (select p) (with-record Indexed p ([A T] [F f] [x v]) (f v)))

; Pattern binder shadows source record variable name: result annotation was
; compiled in the outer context, and generated names cannot capture it.
(record One ([x : Word]))
(: word-projection (Pi ([p : (Record One)]) Word))
(define (word-projection p) (with-record One p ([x p]) p))
(: projection-beta (Pi ([w : Word]) (Id Word (word-projection (make-record One w)) w)))
(define (projection-beta w) (refl Word w))
; Explicit ordinary result annotation works when names in the annotation
; and definition differ; no motive or nested split written by the user.
(: alternate (Pi ([p : (Record One)]) Word))
(define (alternate q) (with-record One q ([x v]) : Word v))

; The dependent result itself is large; not a U-valued motive function.
; Its explicit telescope type is supplied by the ordinary signature.
(: large-result (Pi ([p : (Record Indexed)])
    (Sigma ([T : U]) (-> (get Indexed p A) T))))
(define (large-result p)
  (with-record Indexed p ([A T] [x v] [F f]) (pack T (lambda (z) z))))
; A genuinely dependent large Pi result, separate from the Σ example.
(: end-proof (Pi ([p : (Record Indexed)] [B : U]) (Id (get Indexed p A) (get Indexed p x) (get Indexed p x))))
(define (end-proof p)
  (with-record Indexed p ([A T] [x v] [F f])
    : (Pi ([B : U]) (Id (get Indexed p A) (get Indexed p x) (get Indexed p x)))
    (lambda (B) (refl T v))))
