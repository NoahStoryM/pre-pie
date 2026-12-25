#lang pre-pie
(provide id-inline id-typed id-ann id-separate sealed)

(define (id-inline [A : Type0] [x : A]) : A x)
(define id-typed (λ ([A : Type0] [x : A]) : A x))
(define id-ann (ann (λ (A x) x) (Π ([A : Type0] [x : A]) A)))
(: id-separate (Π ([A : Type0] [x : A]) A))
(define id-separate (λ (A x) x))

(define (id-law [A : Type0] [x : A]) : (= A (id-inline A x) (id-typed A x))
  (refl A (id-ann A x)))
(define (id-law2 [A : Type0] [x : A]) : (= A (id-separate A x) (id-ann A x))
  (refl A (id-typed A x)))
(define id-word (ann (id-typed Word) (-> Word Word)))

; Anonymous typed terms in application head and higher-order argument.
(define (run [x : Word]) : Word ((lambda ([v : Word]) : Word v) x))
(define (run-law [x : Word]) : (= Word (run x) x) (refl Word x))
(define (higher [F : (-> Word Word)] [x : Word]) : Word (F x))
(define (nested [x : Word]) : Word
  (higher (λ ([x : Word]) : Word ((λ ([x : Word]) : Word x) x)) x))

; The full dependent telescope is visible in the annotation and result.
(define self-proof
  (lambda ([A : Type0] [x : A]) : (= A x x) (refl A x)))
(define (pairing [T : Type0] [x : T]) : (Σ ([A : Type0]) A)
  ((λ ([A : Type0] [a : A]) : (Σ ([B : Type0]) B) (pack A a)) T x))

; The zero-binder lambda is still an explicitly checked value, not thunk.
(define empty-value (λ () : Null null))
(define (empty-law) : (= Null empty-value null) (refl Null null))

; Match uses the same bounded annotation adapter as an ordinary typed header.
(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)
(define certificate
  (λ ([p : Marked]) : (= (marked-A p) (marked-x p) (marked-x p))
    (match p [(marked A x proof) proof])))
(define (swap [x : (List Word Word)]) : (List Word Word)
  ((lambda ([x : (List Word Word)]) : (List Word Word)
     (match-define (list a b) x)
     (list Word b Word a))
   x))

; When an independent signature exists, the RHS annotation remains checked.
(: checked-twice (-> Word Word))
(define checked-twice (ann (λ (x) x) (-> Word Word)))
(: checked-lambda (-> Word Word))
(define checked-lambda (lambda ([w : Word]) : Word w))
(define-opaque sealed
  (ann (λ (v) v) (-> Word Word)))

; Definitional equality of all four lambda bodies holds pointwise; no eta.

(define-syntax-rule (keep result unused)
  ((λ ([x : Word]) : Word result) unused))
(define (keep-word [x : Word] [y : Word]) : Word (keep x y))
(define (keep-law [x : Word] [y : Word]) : (= Word (keep-word x y) x)
  (refl Word x))

; Earlier parameter type refers to outer A, not the later binder A.
(define (ambient [A : Type0] [a : A] [w : Word]) : Word
  ((λ ([x : A] [A : Type0] [z : Word]) : Word z) a Word w))

; Recursive typed head: preserve scopes, grouping and automatic currying.
(define ((curried [A : Type0]) [x : A]) : A x)
(define (curried-law [A : Type0] [x : A]) : (= A (curried A x) (id-inline A x))
  (refl A x))
(define curried-word : (-> Word Word) (curried Word))

; Distinct groups may shadow a name. The domain in the inner group refers
; to the outside A until the later A binder enters scope.
(define ((shadow [A : Type0] [a : A]) [x : A] [A : Type0] [w : Word]) : Word w)
(define (shadow-use [x : Word]) : Word (shadow Word x x Null x))

; First or last empty group contributes neither a parameter nor a thunk.
(define (((fold-head) [x : Word])) : Word x)
(define (fold-law [x : Word]) : (= Word (fold-head x) x) (refl Word x))

(define empty-inline : Null null)
(define-opaque hidden-inline : (-> Word Word) (λ (w) w))
(define-opaque ((hidden-group [A : Type0]) [x : A]) : A x)

; No capture in the bounded visible-list adapter when both names differ.
(define ((keep-list [A : Type0] [p : (List A)]) [B : Type0]) : Null
  (match p [(list x) null]))
; Scrutinee name shadowing also requires the *inner* visible type.
(define ((inner-list [p : (List Word)]) [p : (List Null)]) : Null
  (match p [(list x) x]))

; The compiled outer List shape retains outer A under a later shadow.
(define ((keep-scoped-list [A : Type0] [p : (List A)] [f : (-> A Word)]) [A : Type0]) : Word
  (match p [(list x) (f x)]))
