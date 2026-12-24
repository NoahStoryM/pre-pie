; The proposed surface must elaborate into ordinary checked terms like these.
(: Anchor U)
(define Anchor (-> Word Word))
(: anchor Anchor)
(define anchor (lambda (x) x))
(: Null U)
(define Null (Sigma ([f : Anchor]) (Id Anchor anchor f)))
(: null Null)
(define null (pack anchor refl))

(: marked (Pi ([A : U] [x : A] [proof : (Id A x x)])
          (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null)))
(define (marked A x proof) (pack A (pack x (pack proof null))))
(: marked-A (-> (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null) U))
(define (marked-A p) (car p))
(: marked-x (Pi ([p : (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null)]) (marked-A p)))
(define (marked-x p) (car (cdr p)))
(: marked-proof (Pi ([p : (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null)])
                (Id (marked-A p) (marked-x p) (marked-x p))))
(define (marked-proof p) (car (cdr (cdr p))))

; Partial application is checked as a value, not a syntactic macro arity trick.
(: marked-at-Word (Pi ([x : Word] [proof : (Id Word x x)])
          (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null)))
(define marked-at-Word (marked Word))
(: marked-at-x (Pi ([x : Word]) (-> (Id Word x x)
          (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null))))
(define (marked-at-x x) (marked-at-Word x))
(: marked-proof-partial (Pi ([x : Word] [q : (Id Word x x)]) (Id (Id Word x x) (marked-proof (marked-at-x x q)) q)))
(define (marked-proof-partial x q) refl)
(: universe-projection (Pi ([x : Word]) (Id U (marked-A (marked Word x refl)) Word)))
(define (universe-projection x) refl)
(: value-projection (Pi ([x : Word]) (Id Word (marked-x (marked Word x refl)) x)))
(define (value-projection x) refl)
; The exact supplied proof is projected, not identified with all proofs.
(: hidden (Id Anchor anchor anchor))
(define-opaque hidden refl)
(: hidden-projected (Id (Id Anchor anchor anchor) (marked-proof (marked Anchor anchor hidden)) hidden))
(define hidden-projected refl)

; Empty constructor is an ordinary value of Null. Empty call/lambda grouping
; is a surface identity; plain old .pp does not need or accept (empty).
(: empty Null)
(define empty null)
(: empty-beta (Id Null empty null))
(define empty-beta refl)

; One-field record is small Pair Word Null, not Word.
(: One U)
(define One (Pair Word Null))
(: one (-> Word One))
(define (one x) (pack x null))
(: one-x (-> One Word))
(define (one-x p) (car p))
(: one-beta (Pi ([x : Word]) (Id Word (one-x (one x)) x)))
(define (one-beta x) refl)

; A first-class cons can be a checked ordinary function for small products:
; both type parameters and value parameters may be partially applied.
(: pair-cons (Pi ([A : U] [B : U] [x : A] [y : B]) (Pair A B)))
(define (pair-cons A B x y) (pack x y))
(: word-cons (-> Word Word (Pair Word Word)))
(define word-cons (pair-cons Word Word))
(: word-cons-left (Pi ([x : Word]) (-> Word (Pair Word Word))))
(define (word-cons-left x) (word-cons x))
(: pair-cons-beta (Pi ([x : Word] [y : Word]) (Id Word (cdr (word-cons-left x y)) y)))
(define (pair-cons-beta x y) refl)
; A fixed arity List constructor can also be first-class. Variadic List
; written as a macro is a different surface mechanism, not this function.
(: list2 (Pi ([A : U] [B : U] [x : A] [y : B]) (Pair A (Pair B Null))))
(define (list2 A B x y) (pack x (pack y null)))
(: word-list2 (-> Word Word (Pair Word (Pair Word Null))))
(define word-list2 (list2 Word Word))
(: list2-beta (Pi ([x : Word] [y : Word]) (Id Word (car (cdr (word-list2 x y))) y)))
(define (list2-beta x y) refl)
; An actually dependent constructor still requires the dependent family.
(: dependent-cons
  (Pi ([A : U] [B : (-> A U)] [x : A] [y : (B x)])
    (Sigma ([z : A]) (B z))))
(define (dependent-cons A B x y) (pack x y))
(: witness-pair (Pi ([x : Word] [p : (Id Word x x)])
  (Sigma ([x : Word]) (Id Word x x))))
(define (witness-pair x p)
  (dependent-cons Word (lambda (z) (Id Word z z)) x p))
(: witness-beta (Pi ([x : Word] [p : (Id Word x x)]) (Id (Id Word x x) (cdr (witness-pair x p)) p)))
(define (witness-beta x p) refl)

; Source function shorthand versus explicitly curried lambda should yield
; exactly the same scoped core after resolving the same annotation.
(: signed-id (Pi ([A : U] [x : A]) A))
(define (signed-id A x) x)
(: expanded-id (Pi ([T : U] [v : T]) T))
(define expanded-id (lambda (T v) v))
(: signed-projector (Pi ([p : (Sigma ([T : U] [y : T] [q : (Id T y y)]) Null)]) (marked-A p)))
(define (signed-projector p) (marked-x p))
(: expanded-projector (Pi ([r : (Sigma ([S : U] [z : S] [e : (Id S z z)]) Null)]) (marked-A r)))
(define expanded-projector (lambda (r) (marked-x r)))
