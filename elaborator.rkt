#lang racket/base
(require racket/match
         (prefix-in old: "private/check.rkt")
         (prefix-in local: "private/local-check.rkt")
         (prefix-in local-ev: "private/local-evidence-source.rkt")
         (only-in "private/normalize.rkt" [call-with-budget n:call-with-budget])
         (prefix-in ev: "private/evidence-source.rkt")
         (prefix-in se: "private/scoped-evidence.rkt")
         "private/core.rkt" "private/evidence.rkt"
         "private/precise-evidence.rkt"
         "kernel.rkt")
(provide check-source source-checked? source-checked-declarations
         verify-source check-source/verified
         (rename-out [old:exn:fail:pre-pie? exn:fail:pre-pie?]
                     [old:exn:fail:pre-pie-source exn:fail:pre-pie-source]
                     [se:exn:fail:evidence-budget? exn:fail:evidence-budget?])
         (struct-out exn:fail:verification)
         (struct-out exn:fail:budget)
         (struct-out exn:fail:core))
;; A source-checked handle contains the exact syntax-object sequence accepted
;; by the frozen checker and its immutable ordered identity snapshot.
;; Neither handle constructor nor signature/entries are public.
(struct source-checked (forms entries local?))
;; Only the new source form takes the isolated elaboration path.
;; Old raw source and every old declaration path still use the frozen engine.
(define (contains-local? s)
  (or (eq? (syntax-e s) '#%local-definitions)
      (let ([xs (syntax->list s)]) (and xs (ormap contains-local? xs)))))
(struct exn:fail:verification exn:fail (stage source) #:transparent)
(define (disagree stage stx msg)
  (raise (exn:fail:verification (format "pre-pie verification (~a): ~a" stage msg)
                                (current-continuation-marks) stage stx)))
(define (check-source forms #:budget [budget 1000000])
  (unless (and (list? forms) (andmap syntax? forms))
    (raise-argument-error 'check-source "(listof syntax?)" forms))
  (unless (exact-nonnegative-integer? budget)
    (raise-argument-error 'check-source "exact-nonnegative-integer?" budget))
  ;; Copy the list spine, retain the original scoped syntax objects. Base
  ;; supplies the already resolved ordinary declaration closure just once.
  (define snapshot (for/list ([f forms]) f))
  (define local? (ormap contains-local? snapshot))
  (define-values (sig names)
    (n:call-with-budget budget (lambda () ((if local? local:elaborate old:elaborate) snapshot))))
  (source-checked snapshot
    (for/list ([name names]) ((if local? local:lookup-declaration old:lookup-declaration) sig name))
    local?))
(define (source-checked-declarations checked)
  (map old:binding-name (source-checked-entries checked)))

;; Exact scoped comparison, with Global UIDs consistently remapped by
;; declaration order. This never uses printed/core->datum names as identity.
(define (rename-core t ids)
  (define (go t) (rename-core t ids))
  (match t
    [(Global id name) (Global (hash-ref ids id) name)]
    [(Pi a b) (Pi (go a) (go b))]
    [(Sigma a b) (Sigma (go a) (go b))]
    [(Pack a b) (Pack (go a) (go b))]
    [(App f a) (App (go f) (go a))]
    [(Id a x y) (Id (go a) (go x) (go y))]
    [(Split p m k) (Split (go p) (go m) (go k))]
    [(J p m k) (J (go p) (go m) (go k))]
    [(Lam b) (Lam (go b))]
    [_ t]))
(define (same! expected actual label stx)
  (unless (equal? expected actual)
    (disagree 'correspondence stx (format "scoped core differs for ~a" label))))
(define (compare-snapshot checked raw precise budget)
  (define entries (source-checked-entries checked))
  (define forms (source-checked-forms checked))
  (same! (length entries) (length raw) 'declaration-count #f)
  (same! (length raw) (length precise) 'projected-declaration-count #f)
  (define ids (make-hasheq))
  (for ([b entries] [d raw] [p precise] [i (in-naturals)])
    (define stx (list-ref forms (* 2 i)))
    (define name (old:binding-name b))
    (same! (list name (old:binding-transparent? b))
           (list (Decl-name d) (Decl-transparent? d)) 'ordered-signature stx)
    (same! (list (Decl-id d) (Decl-name d) (Decl-transparent? d))
           (list (Decl-id p) (Decl-name p) (Decl-transparent? p))
           'projection-identity stx)
    (same! (se:erase-evidence (Decl-type d)) (se:erase-evidence (Decl-type p))
           'projection-type stx)
    (same! (se:erase-evidence (Decl-body d)) (se:erase-evidence (Decl-body p))
           'projection-body stx)
    (same! (rename-core (old:binding-type b) ids)
           (se:erase-evidence (Decl-type p)) name stx)
    (when (old:binding-transparent? b)
      (same! (rename-core (old:binding-body b) ids)
             (se:erase-evidence (Decl-body p)) name stx))
    (hash-set! ids (old:binding-id b) (Decl-id p)))
  ;; Opaque bodies were discarded by source checking and must never be
  ;; revealed by a checked signature. To compare the actual source RHS before
  ;; opacity hides it, replay the same ordinary source prefix through the
  ;; unchanged checker. This separate budget is explicit, never a retry.
  (when (ormap (lambda (b) (not (old:binding-transparent? b))) entries)
    (n:call-with-budget budget
      (lambda ()
        (define local? (source-checked-local? checked))
        (define elaborate (if local? local:elaborate old:elaborate))
        (define check-closed (if local? local:check-closed old:check-closed))
        (define add-declaration (if local? local:add-declaration old:add-declaration))
        (define lookup (if local? local:lookup-declaration old:lookup-declaration))
        (define-values (empty names) (elaborate '()))
        (define ids (make-hasheq))
        (let loop ([fs forms] [ds precise] [os empty])
          (unless (null? ds)
            (define d (car ds))
            (define annotation (car fs))
            (define definition (cadr fs))
            (unless (Decl-transparent? d)
              (define type (caddr (syntax->list annotation)))
              (match-define (list kind lhs rhs) (syntax->list definition))
              (define body
                (if (pair? (syntax-e lhs))
                    (quasisyntax/loc definition
                      (lambda (#,@(cdr (syntax->list lhs))) #,rhs))
                    rhs))
              (define-values (old-t old-a) (check-closed body type os))
              (same! (rename-core old-a ids) (se:erase-evidence (Decl-type d))
                     'opaque-type annotation)
              (same! (rename-core old-t ids) (se:erase-evidence (Decl-body d))
                     'opaque-body definition))
            (define-values (next name) (add-declaration os annotation definition))
            (hash-set! ids (old:binding-id (lookup next name)) (Decl-id d))
            (loop (cddr fs) (cdr ds) next)))))))
(define (verify-source checked
                       #:producer-budget [producer-budget 1000000]
                       #:verification-budget [verification-budget 1000000]
                       #:comparison-budget [comparison-budget producer-budget])
  (unless (source-checked? checked)
    (raise-argument-error 'verify-source "source-checked?" checked))
  (unless (exact-nonnegative-integer? comparison-budget)
    (raise-argument-error 'verify-source "exact-nonnegative-integer?" comparison-budget))
  ;; Distinct budgets; no silent escalation or fallback. The producer is
  ;; independently applied to exactly the stored source syntax sequence.
  (define-values (unused-sig raw)
    (with-handlers ([ev:exn:fail:pre-pie?
                     (lambda (e) (disagree 'producer (ev:exn:fail:pre-pie-source e)
                                           (exn-message e)))])
      (se:call-with-evidence-budget producer-budget
        (lambda () ((if (source-checked-local? checked) local-ev:elaborate/evidence ev:elaborate/evidence) (source-checked-forms checked))))))
  (define precise (precise-declarations raw))
  (define verified (verify-signature precise #:budget verification-budget))
  ;; Independent output checking plus exact finite-input correspondence.
  ;; Neither amounts to a general theorem of source elaboration fidelity.
  (compare-snapshot checked raw precise comparison-budget)
  verified)
(define (check-source/verified forms #:budget [budget 1000000]
                               #:producer-budget [producer-budget budget]
                               #:verification-budget [verification-budget budget]
                               #:comparison-budget [comparison-budget producer-budget])
  (define checked (check-source forms #:budget budget))
  (values checked (verify-source checked
                                #:producer-budget producer-budget
                                #:verification-budget verification-budget
                                #:comparison-budget comparison-budget)))
