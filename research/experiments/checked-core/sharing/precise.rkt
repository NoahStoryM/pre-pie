#lang racket/base
(require racket/match "../../../../private/core.rkt" "../verify.rkt")
(provide precise-declarations precise-term precise-type)
;; Structural evidence projection. Modes follow the frozen independent
;; verifier's ordinary typing judgments; no typing judgments are memoized.
;; The operation is scope-preserving: no binder is inserted/removed, no
;; index transformed, no global resolved, and no type normalized.
;; Sharing by node identity is justified *only* for this pure syntax
;; transformation. The checker still forms/checks every resulting witness in
;; its actual signature and local context.
(define (make-project trim-synth?)
  (define form-memo (make-hasheq))
  (define check-memo (make-hasheq))
  (define infer-memo (make-hasheq))
  (define (cache table t f) (hash-ref! table t (lambda () (f t))))
  (define (form t)
    (cache form-memo t
      (lambda (x)
        (match x
          [(Univ) x]
          [(Pi a b) (Pi (form a) (form b))]
          [(Sigma a b) (Sigma (form a) (form b))]
          [(Id a l r) (Id (form a) (check l) (check r))]
          [_ (infer x)]))))
  (define (check t)
    (cache check-memo t
      (lambda (x)
        (match x
          ;; Expected type is supplied by the checking judgment. The
          ;; annotation is evidence for synthesis, not another primitive.
          [(Ann e _) (check e)]
          [(Lam b) (Lam (check b))]
          [(Pack a b) (Pack (check a) (check b))]
          [(Refl) x]
          [_ (infer x)]))))
  (define (infer t)
    (cache infer-memo t
      (lambda (x)
        (match x
          ;; Preserve the witness at the inference boundary; its body is
          ;; checked and its type formed by the independent verifier.
          [(Ann e a)
           (define bare (let peel ([t e]) (if (Ann? t) (peel (Ann-term t)) t)))
           ;; A well-typed ordinary synthesizing term can be synthesized
           ;; directly; any conversion previously asserted by its annotation
           ;; is still checked by the independent verifier at the use.
           ;; Preserve evidence at checking-only introductions.
           (if (or (not trim-synth?) (Lam? bare) (Pack? bare) (Refl? bare))
               (Ann (check e) (form a))
               (infer e))]
          [(App f a) (App (infer f) (check a))]
          [(Split p m k) (Split (infer p) (form m) (check k))]
          [(J p m k) (J (infer p) (form m) (check k))]
          [(or (Pi _ _) (Sigma _ _) (Id _ _ _)) (form x)]
          [_ x]))))
  (values form check))
(define (precise-declarations ds #:trim-synth? [trim-synth? #t])
  (define-values (form check) (make-project trim-synth?))
  (for/list ([d ds])
    (match-define (Decl id name ty body transparent?) d)
    (Decl id name (form ty) (check body) transparent?)))
(define (precise-term e)
  (define-values (_ check) (make-project #t))
  (check e))
(define (precise-type t)
  (define-values (form _) (make-project #t))
  (form t))
