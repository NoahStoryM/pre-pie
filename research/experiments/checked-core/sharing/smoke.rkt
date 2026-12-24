#lang racket/base
(require rackunit "precise.rkt" "../evidence/bridge.rkt"
         "../evidence/scoped-evidence.rkt" "../verify.rkt"
         "../../../../private/core.rkt"
         (prefix-in producer: "../evidence/elaborate-evidence.rkt"))
(define empty (verify-signature '()))
(define-values (src-sig ds _) (export/evidence '()))
(define (open-probe telescope source type)
  (define-values (e a ctx) (open/evidence src-sig telescope source type))
  (define coarse (verify-term empty e a #:context ctx))
  (define precise (verify-term empty (precise-term e) (precise-type a) #:context (map precise-type ctx)))
  (check-equal? (checked-term-term precise) (checked-term-term coarse))
  (check-equal? (checked-term-type precise) (checked-term-type coarse))
  (check-equal? (checked-term-normal-form precise) (checked-term-normal-form coarse)))
(open-probe '((A U) (x A) (y A) (p (Id A x y)))
            '(J p (z q (Id A z x)) refl) '(Id A y x))
(open-probe '((A U) (x A))
            '(cdr (ann (cons A x) (Sigma ([B : U]) B))) 'A)
(open-probe '((A U) (x A))
            '((ann (lambda (B y) y) (Pi ([B : U] [y : B]) B)) A x) 'A)
(open-probe '((A U) (x A) (p (Id A x x)))
            '(J p (y q (Id (Id A x y) q q)) refl)
            '(Id (Id A x x) p p))
(open-probe '((A U) (x A) (p (Sigma ([B : U]) B)))
            '(split p (z (car z)) ((B y) y)) '(car p))
;; A shared syntactic node used both in check and synth must retain
;; different projections. This is a normal well-typed scoped expression.
(define w (Word))
(define u (Univ))
(define fty (Pi u u))
(define f (Ann (Lam (Var 0)) fty))
(define body (Pack f (App f w)))
(define ty (Sigma fty u))
(define d (Decl 'p 'p ty body #t))
(define projected (car (precise-declarations (list d))))
(check-true (Lam? (Pack-first (Decl-body projected))))
(check-true (Ann? (App-operator (Pack-second (Decl-body projected)))))
(define sig (verify-signature (list projected)))
(check-true (verified? sig))
;; Same immutable lambda appears in two distinct typed binders. Cache of
;; projection is sound because it does not cache a judgment against expected.
;; A wrong second type must still be independently rejected.
(define shared-lam (Lam (Var 0)))
(define shared-pair (Pack shared-lam shared-lam))
(define good-type (Sigma (Pi w w) (Pi u u)))
(define bad-type (Sigma (Pi w w) (Pi w u)))
(define shared-precise (precise-term shared-pair))
(check-true (eq? (Pack-first shared-precise) (Pack-second shared-precise)))
(check-true (checked-term? (verify-term empty shared-precise good-type)))
(check-exn exn:fail:core? (lambda () (verify-term empty shared-precise bad-type)))
;; Opaque declarations: corrected source body must still be checked, identity
;; retained, and declaration must stay hidden after verification.
(define a-id (gensym 'A))
(define b-id (gensym 'A))
(define s (verify-signature (precise-declarations
          (list (Decl a-id 'A u w #f) (Decl b-id 'A u w #f)))))
(check-exn exn:fail:core?
   (lambda () (verify-term s (Refl) (Id u (Global a-id 'A) (Global b-id 'A)))))
(check-exn exn:fail:core?
   (lambda () (verify-term s (Refl) (Id u (Global a-id 'A) w))))
(check-exn exn:fail:core?
   (lambda () (verify-signature (precise-declarations (list (Decl 'x 'x w (Ann w u) #f))))))
;; A plain source application has an operator lambda that really needs
;; explicit synthesis evidence. Confirm the projection is not "erase all Ann".
(define-values (id-sig id-ds id-steps)
  (export/evidence
   (source-forms
    (open-input-string "(: idw (-> Word Word)) (define idw ((ann (lambda (A x) x) (Pi ([A : U] [x : A]) A)) Word))"))))
(define id-projected (car (precise-declarations id-ds)))
(define id-core (Decl-body id-projected))
(check-true (Ann? (App-operator id-core)))
(check-true (Lam? (Ann-term (App-operator id-core))))
(check-true (Lam? (Lam-body (Ann-term (App-operator id-core)))))
(check-true (checked-term? (verify-term empty id-core (Decl-type id-projected))))
(check-exn exn:fail:core?
   (lambda () (verify-term empty (erase-evidence id-core) (Decl-type id-projected))))
;; Correct checking-only term with no operator evidence is still rejected
;; in synthesis. Precise projection does NOT invent witnesses.
(check-exn exn:fail:core?
   (lambda () (verify-term empty (precise-term (App (Lam (Var 0)) w)) u)))
;; Projection is not a validator for an arbitrary (erroneous) ascription.
;; It may forget that assertion, leaving a mathematically valid expression.
;; The source producer still rejects the actual ill-typed source ascription.
(define wrong-ascription (Ann w w))
(check-exn exn:fail:core? (lambda () (verify-term empty wrong-ascription u)))
(check-true (checked-term? (verify-term empty (precise-term wrong-ascription) u)))
(check-exn producer:exn:fail:pre-pie?
  (lambda ()
    (export/evidence (source-forms (open-input-string "(: bad U) (define bad (ann Word Word))")))))
(displayln "PASS open ΠΣId, shared ordinary nodes, independent opacity and negative checks")
