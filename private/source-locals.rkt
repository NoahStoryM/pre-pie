#lang racket/base
(require racket/list racket/match)
;; Source-only adapter, shared by the erased source checker and witness
;; producer. No Kernel constructor or trusted evidence is introduced here.
(provide call-with-source-locals source-local-head?
         local-def? local-reference local-entries local-wrap)
(define enabled? (make-parameter #f))
(define (call-with-source-locals on? thunk)
  (parameterize ([enabled? on?]) (thunk)))
(define (source-local-head? stx)
  (and (enabled?) (eq? (syntax-e stx) '#%local-definitions)))
;; A transparent definition is a checked pair in its original context,
;; unlike an abstract parameter which occupies a de Bruijn slot.
(struct local-def (term type) #:transparent)
(define (local-reference entry depth shift)
  (values (shift (local-def-term entry) depth)
          (shift (local-def-type entry) depth)))
(define (local-entries group sig ctx infer stx-list name-of reject)
  (define pairs
    (for/list ([b (stx-list group)])
      (match (stx-list b)
        [(list x rhs)
         (define key (name-of x))
         ;; All entries in this group use the same outer context. Even an
         ;; anonymous or unused RHS has an independent synthesis obligation.
         (define-values (value type) (infer rhs sig ctx))
         (cons key (local-def value type))]
        [_ (reject b "bad internal local definition")])))
  (unless (= (length pairs) (length (remove-duplicates (map car pairs))))
    (reject group "duplicate internal local definition"))
  pairs)
;; The source checker and evidence producer supply their existing Core
;; shift and App/Lam constructors. The latter additionally annotates Lam
;; with Pi evidence. Every checked RHS remains in the witness as a dummy
;; beta redex even when its transparent value disappears from the result.
(define (local-wrap entries term type wrap)
  (for/fold ([value term]) ([p (in-list (reverse entries))])
    (define entry (cdr p))
    (wrap value type (local-def-term entry) (local-def-type entry))))
