#lang racket/base
(require racket/match racket/list
         "../../../private/core.rkt" "../../../private/normalize.rkt")
;; Isolated checked-core experiment. Raw input constructors carry no authority.
(provide (struct-out Ann) (struct-out Decl) (struct-out exn:fail:core)
         verify-signature verify-term verified? checked-term? checked-term-term checked-term-type checked-term-normal-form)
(struct Ann (term type) #:transparent)
(struct Decl (id name type body transparent?) #:transparent)
(struct entry (name type reveal))
(struct verified (table))
(struct checked-term (term type signature context))
(struct exn:fail:core exn:fail ())
(define (fail msg)
  (raise (exn:fail:core msg (current-continuation-marks))))
(define (bad reason) (fail (format "checked-core: ~a" reason)))
(define (guard x reason) (unless x (bad reason)))
;; Accept only the exact, ordinary representation constructors.
(define raw-types (list struct:Var struct:Global struct:Univ struct:Word
                        struct:Pi struct:Lam struct:App struct:Sigma struct:Pack
                        struct:Split struct:Id struct:Refl struct:J struct:Ann))
(define (plain-struct! x allowed reason)
  (guard (not (impersonator? x)) reason)
  (define-values (type skipped?) (struct-info x))
  (guard (and (not skipped?) (memq type allowed)) reason))
(define (raw! x) (plain-struct! x raw-types "noncanonical raw node"))
(define (with-limit budget thunk)
  (guard (exact-nonnegative-integer? budget) "invalid budget")
  (call-with-budget budget thunk))
(define (signature-entry sig id)
  (or (hash-ref sig id #f) (bad "unknown global identity")))
(define ((reveal sig) id) (entry-reveal (signature-entry sig id)))
(define (whnf t sig) (weak-head t (reveal sig)))
(define (conv a b sig) (convertible? a b (reveal sig)))
(define (small-max x y) (if (and (eq? x 'small) (eq? y 'small)) 'small 'large))
;; Context contains each type relative to the immediately preceding context.
;; Types and terms returned from all judgments are annotation-free scoped core.
(define (form raw sig ctx)
  (raw! raw)
  (match raw
    [(Univ) (values (Univ) 'large)]
    [(or (Pi a b) (Sigma a b))
     (define-values (domain s) (form a sig ctx))
     (define-values (range t) (form b sig (cons domain ctx)))
     (values ((if (Pi? raw) Pi Sigma) domain range) (small-max s t))]
    [(Id a x y)
     (define-values (carrier sort) (form a sig ctx))
     (values (Id carrier (check x carrier sig ctx) (check y carrier sig ctx)) sort)]
    [_
     (define-values (t ty) (infer raw sig ctx))
     (guard (conv ty (Univ) sig) "not a type")
     (values t 'small)]))
(define (infer raw sig ctx)
  (raw! raw)
  (match raw
    [(Var i)
     (guard (and (exact-nonnegative-integer? i) (< i (length ctx))) "out-of-scope variable")
     (values (Var i) (shift (list-ref ctx i) (add1 i)))]
    [(Global id name)
     (guard (and (symbol? id) (symbol? name)) "malformed global identity")
     (define item (signature-entry sig id))
     ;; Spelling is diagnostic only. Canonicalize to the entry, never resolve by name.
     (guard (eq? name (entry-name item)) "global diagnostic name mismatch")
     (values (Global id (entry-name item)) (entry-type item))]
    [(Word) (values (Word) (Univ))]
    [(Univ) (bad "U is not its own inhabitant")]
    [(or (Pi _ _) (Sigma _ _) (Id _ _ _))
     (define-values (ty sort) (form raw sig ctx))
     (guard (eq? sort 'small) "large type is not an inhabitant of U")
     (values ty (Univ))]
    [(Ann e a)
     (define-values (ty sort) (form a sig ctx))
     (values (check e ty sig ctx) ty)]
    [(App f x)
     (define-values (f* ft) (infer f sig ctx))
     (match (whnf ft sig)
       [(Pi a b)
        (define x* (check x a sig ctx))
        (values (App f* x*) (instantiate b x*))]
       [_ (bad "application operator is not Pi")])]
    [(Split p m k)
     (define-values (p* pt) (infer p sig ctx))
     (match (whnf pt sig)
       [(Sigma a b)
        (define-values (m* sort) (form m sig (cons pt ctx)))
        ;; Preserve z, add 2 branch binders below it, replace z with pack #1 #0.
        (define kt (instantiate (shift m* 2 1) (Pack (Var 1) (Var 0))))
        (define k* (check k kt sig (list* b a ctx)))
        (values (Split p* m* k*) (instantiate m* p*))]
       [_ (bad "split scrutinee is not Sigma")])]
    [(J p m k)
     (define-values (p* pt) (infer p sig ctx))
     (match (whnf pt sig)
       [(Id a x y)
        (define p-type (Id (shift a 1) (shift x 1) (Var 0)))
        (define-values (m* sort) (form m sig (list* p-type a ctx)))
        (define k* (check k (instantiate-two m* x (Refl)) sig ctx))
        (values (J p* m* k*) (instantiate-two m* y p*))]
       [_ (bad "J scrutinee is not Id")])]
    [_ (bad "unsupported or checking-only raw term; add explicit Ann")]))
(define (check raw expected sig ctx)
  (raw! raw)
  ;; expected is already well-formed annotation-free core in ctx.
  (match raw
    [(Lam b)
     (match (whnf expected sig)
       [(Pi a c) (Lam (check b c sig (cons a ctx)))]
       [_ (bad "lambda requires Pi")])]
    [(Pack x y)
     (match (whnf expected sig)
       [(Sigma a b) (define x* (check x a sig ctx))
                    (Pack x* (check y (instantiate b x*) sig ctx))]
       [_ (bad "pack requires Sigma")])]
    [(Refl)
     (match (whnf expected sig)
       [(Id _ x y) (guard (conv x y sig) "refl endpoints not convertible") (Refl)]
       [_ (bad "refl requires Id")])]
    [_
     (define-values (t ty) (infer raw sig ctx))
     (guard (conv ty expected sig) "type mismatch")
     t]))
(define (verify-signature ds #:budget [budget 1000000])
  (with-limit budget
    (lambda ()
      (guard (and (not (impersonator? ds)) (list? ds)) "signature must be a declaration list")
      (verified
       (for/fold ([sig (hasheq)]) ([d (in-list ds)])
         (plain-struct! d (list struct:Decl) "noncanonical declaration")
         (match d
           [(Decl id name ty body transparent?)
            (guard (and (symbol? id) (symbol? name) (boolean? transparent?))
                   "malformed declaration identity")
            (guard (not (hash-has-key? sig id)) "duplicate global identity")
            (define-values (ty* sort) (form ty sig '()))
            (define body* (check body ty* sig '()))
            (hash-set sig id (entry name ty* (and transparent? body*)))]
           [_ (bad "malformed declaration")]))))))
(define (verify-term v raw type #:context [context '()] #:budget [budget 1000000])
  ;; Caller context is raw types oldest first, each in its prefix.
  (guard (and (not (impersonator? v)) (verified? v)) "expected independently verified signature")
  (guard (and (not (impersonator? context)) (list? context)) "context must be a type list")
  (define sig (verified-table v))
  (with-limit budget
    (lambda ()
      (define ctx
        (for/fold ([ctx '()]) ([a (in-list context)])
          (define-values (a* sort) (form a sig ctx))
          (cons a* ctx)))
      (define-values (a sort) (form type sig ctx))
      (checked-term (check raw a sig ctx) a v ctx))))
(define (checked-term-normal-form c #:budget [budget 1000000])
  (guard (and (not (impersonator? c)) (checked-term? c)) "expected independently checked term")
  (with-limit budget
    (lambda () (normalize (checked-term-term c)
                          (reveal (verified-table (checked-term-signature c)))))))
