#lang racket/base
(require racket/match "../../../../private/core.rkt" "../verify.rkt"
         (prefix-in old: "../../../../private/normalize.rkt"))
(provide shift instantiate instantiate-two weak-head convertible? erase-evidence
         call-with-evidence-budget evidence-steps (struct-out exn:fail:evidence-budget))
;; Isolated annotation-aware transformations. Ann adds no binder.
;; Separate traversal fuel: an evidence budget is not the frozen normalizer budget.
(struct exn:fail:evidence-budget exn:fail ())
(define fuel (make-parameter #f))
(define counter (make-parameter #f))
(define (evidence-steps) (and (counter) (unbox (counter))))
(define (call-with-evidence-budget n thunk)
  (unless (exact-nonnegative-integer? n) (raise-argument-error 'evidence-budget "exact-nonnegative-integer?" n))
  (parameterize ([fuel (box n)] [counter (box 0)])
    (old:call-with-budget n thunk)))
(define (tick!)
  (when (fuel)
    (define left (unbox (fuel)))
    (when (zero? left) (raise (exn:fail:evidence-budget "annotation traversal exhausted (no judgment)" (current-continuation-marks))))
    (set-box! (fuel) (sub1 left))
    (set-box! (counter) (add1 (unbox (counter))))))
(define (shift t amount [cutoff 0])
  (let recur ([t t] [cutoff cutoff])
    (tick!)
    (match t
      [(Ann t a) (Ann (recur t cutoff) (recur a cutoff))]
      [(Var i) (if (>= i cutoff) (Var (+ i amount)) t)]
      [(Pi a b) (Pi (recur a cutoff) (recur b (add1 cutoff)))]
      [(Sigma a b) (Sigma (recur a cutoff) (recur b (add1 cutoff)))]
      [(Split p m k) (Split (recur p cutoff)
                            (recur m (add1 cutoff))
                            (recur k (+ cutoff 2)))]
      [(Id a l r) (Id (recur a cutoff) (recur l cutoff) (recur r cutoff))]
      [(J p m k) (J (recur p cutoff) (recur m (+ cutoff 2)) (recur k cutoff))]
      [(Lam b) (Lam (recur b (add1 cutoff)))]
      [(App f a) (App (recur f cutoff) (recur a cutoff))]
      [(Pack a b) (Pack (recur a cutoff) (recur b cutoff))]
      [_ t])))

;; Replace the variable belonging to the removed binder. A replacement is
;; weakened under nested binders, and variables beyond the removed binder
;; get one index closer. The same operation instantiates a Pi and a lambda.
(define (instantiate body replacement)
  (let recur ([t body] [depth 0])
    (tick!)
    (match t
      [(Ann t a) (Ann (recur t depth) (recur a depth))]
      [(Var i) (cond [(= i depth) (shift replacement depth)]
                     [(> i depth) (Var (sub1 i))]
                     [else t])]
      [(Pi a b) (Pi (recur a depth) (recur b (add1 depth)))]
      [(Sigma a b) (Sigma (recur a depth) (recur b (add1 depth)))]
      [(Split p m k) (Split (recur p depth)
                            (recur m (add1 depth))
                            (recur k (+ depth 2)))]
      [(Id a l r) (Id (recur a depth) (recur l depth) (recur r depth))]
      [(J p m k) (J (recur p depth) (recur m (+ depth 2)) (recur k depth))]
      [(Lam b) (Lam (recur b (add1 depth)))]
      [(App f a) (App (recur f depth) (recur a depth))]
      [(Pack a b) (Pack (recur a depth) (recur b depth))]
      [_ t])))

;; Simultaneously instantiate x then y in the telescope x,y; neither
;; replacement lives under the telescope or refers to the removed binders.
(define (instantiate-two body x y)
  (instantiate (instantiate body (shift y 1)) x))

;; Reveal supplies closed checked bodies for transparent globals only.
(define (weak-head t reveal)
  (tick!)
  (match t
    [(Ann term _) (weak-head term reveal)]
    [(Global id _) (define body (reveal id))
                   (if body (weak-head body reveal) t)]
    [(App f a)
     (match (weak-head f reveal)
       [(Lam b) (weak-head (instantiate b a) reveal)]
       [head (App head a)])]
    [(Split p m k)
     (match (weak-head p reveal)
       [(Pack a b) (weak-head (instantiate-two k a b) reveal)]
       [head (Split head m k)])]
    [(J p m k)
     (match (weak-head p reveal)
       [(Refl) (weak-head k reveal)]
       [head (J head m k)])]
    [_ t]))

(define (erase-evidence t)
  (tick!)
  (match t
    [(Ann e _) (erase-evidence e)]
    [(or (Pi a b) (Sigma a b) (Pack a b) (App a b))
     ((cond [(Pi? t) Pi] [(Sigma? t) Sigma] [(Pack? t) Pack] [else App])
      (erase-evidence a) (erase-evidence b))]
    [(or (Id a b c) (Split a b c) (J a b c))
     ((cond [(Id? t) Id] [(Split? t) Split] [else J])
      (erase-evidence a) (erase-evidence b) (erase-evidence c))]
    [(Lam b) (Lam (erase-evidence b))]
    [_ t]))
(define (convertible? a b reveal)
  (old:convertible? (erase-evidence a) (erase-evidence b)
                    (lambda (id) (define b (reveal id)) (and b (erase-evidence b)))))
