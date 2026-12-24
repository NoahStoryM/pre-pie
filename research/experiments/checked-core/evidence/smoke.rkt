#lang racket/base
(require rackunit racket/port racket/match
         "bridge.rkt" "scoped-evidence.rkt" "../verify.rkt"
         (prefix-in es: "scoped-evidence.rkt") (prefix-in ev: "elaborate-evidence.rkt")
         "../../../../private/core.rkt"
         (prefix-in old: "../../../../private/check.rkt")
         (prefix-in n: "../../../../private/normalize.rkt"))
(define (forms s) (source-forms (open-input-string s)))
(define sample #<<PP
(: alias U)
(define alias Word)
(: Seal U)
(define-opaque Seal alias)
(: id (Pi ([A : U] [x : A]) A))
(define (id A x) x)
(: idw (-> Word Word))
(define idw ((ann (lambda (A x) x) (Pi ([A : U] [x : A]) A)) Word))
(: proj (-> Word Word))
(define (proj x) (cdr (ann (cons Word x) (Sigma ([A : U]) A))))
(: spl (-> Word Word))
(define (spl x) (split (ann (cons Word x) (Sigma ([A : U]) A))
                       (z (car z)) ((A w) w)))
(: red U)
(define red (J (ann refl (Id U Word Word)) (y p U) Word))
(: proof (Id U alias Word))
(define-opaque proof refl)
(: neutral U)
(define neutral (J proof (y p U) Word))
(: opaque-id (-> Seal Seal))
(define (opaque-id x) x)
(: shadow (Pi ([A : U] [x : A]) (-> A A)))
(define (shadow A x) (lambda (x) x))
(: motive-proof (Pi ([A : U] [x : A] [y : A] [p : (Id A x y)])
                    (Id (Id A x y) p p)))
(define (motive-proof A x y p)
  (J p (z q (Id (Id A x z) q q)) refl))
PP
)
(define fs (forms sample))
(define-values (sig ds steps) (export/evidence fs #:budget 10000000))
(printf "Exported ~a declarations; annotation traversal ~a\n" (length ds) steps)
(define checked (recheck/evidence ds #:budget 10000000))
(check-true (verified? checked))
(define-values (old-sig old-names) (n:call-with-budget 10000000 (lambda () (old:elaborate fs))))
;; Rechecking accepts every declaration and preserves exact old scoped core after
;; globally consistent renaming of independently allocated global identities.
(define old->new (make-hasheq))
(define (rekey t)
  (match t
    [(Global id name) (Global (hash-ref old->new id) name)]
    [(or (Pi a b) (Sigma a b) (Pack a b) (App a b))
     ((cond [(Pi? t) Pi] [(Sigma? t) Sigma] [(Pack? t) Pack] [else App]) (rekey a) (rekey b))]
    [(or (Id a b c) (Split a b c) (J a b c))
     ((cond [(Id? t) Id] [(Split? t) Split] [else J]) (rekey a) (rekey b) (rekey c))]
    [(Lam b) (Lam (rekey b))]
    [_ t]))
(for ([d ds] [name old-names])
  (define b (old:lookup-declaration old-sig name))
  (hash-set! old->new (old:binding-id b) (Decl-id d))
  (check-equal? (erase-evidence (Decl-type d)) (rekey (old:binding-type b)))
  (when (old:binding-transparent? b)
    (check-equal? (erase-evidence (Decl-body d)) (rekey (old:binding-body b)))))
(define-values (e a ctx) (open/evidence sig '((A U) (x A) (y A) (p (Id A x y)))
                                      '(J p (z q (Id A z x)) refl) '(Id A y x)))
(check-true (checked-term? (verify-term checked e a #:context ctx)))
(displayln "PASS open J and old/new core equality")
;; Independent verifier sees ordinary typed syntax, never surface syntax.
;; The old source rejects these and the experimental source also rejects.
(for ([bad (list
   "(: x U) (define x U)"
   "(: x U) (define x (-> U Word))"
   "(: x Word) (define x Word)"
   "(: x U) (define x x)"
   "(: x U) (define-opaque x U)"
   "(: x (-> Word Word)) (define x (lambda (a) U))"
   "(: x U) (define x (car Word))"
   "(: x U) (define x (J Word (y q U) Word))"
   "(: x U) (define x (ann (lambda (a) a) Word))"
   "(: A U) (define-opaque A Word) (: p (Id U A Word)) (define p refl)"
   "(: f (Pi ([A : U] [x : A] [y : A] [p : (Id A x y)]) (Id A x y))) (define (f A x y p) refl)"
   "(: p (Pair Word Word)) (define p (cons Word Word))")])
  (check-exn old:exn:fail:pre-pie? (lambda () (old:elaborate (forms bad))))
  (check-exn ev:exn:fail:pre-pie? (lambda () (export/evidence (forms bad)))))
;; The original erased term is mathematically legal, but cannot synthesize
;; without a witness at the lambda in its application. This is evidence loss,
;; not a missing logical primitive.
(define idw (list-ref ds 3))
(define empty (verify-signature '()))
(check-exn exn:fail:core? (lambda () (verify-term empty
                                       (erase-evidence (Decl-body idw))
                                       (erase-evidence (Decl-type idw)))))
(check-true (checked-term? (verify-term empty (Decl-body idw) (Decl-type idw))))
;; Incorrect evidence is rejected even if the erased expression was legal.
(check-exn exn:fail:core? (lambda () (verify-term empty (Ann (Decl-body idw) (Word))
                                               (Decl-type idw))))
(check-exn es:exn:fail:evidence-budget? 
           (lambda () (export/evidence fs #:budget 0)))
(displayln "PASS source negatives, evidence loss, wrong evidence and distinct exhaustion")
