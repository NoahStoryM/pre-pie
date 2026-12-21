#lang racket/base
(require racket/match "core.rkt")
(provide (struct-out exn:fail:budget) call-with-budget
         shift instantiate weak-head normalize convertible?)
(struct exn:fail:budget exn:fail ())
(define fuel (make-parameter #f))
(define (call-with-budget n thunk)
  (parameterize ([fuel (box n)]) (thunk)))
(define (tick!)
  (define supply (fuel))
  (when supply
    (define left (unbox supply))
    (when (zero? left)
      (raise (exn:fail:budget "pre-pie: normalization budget exhausted (no judgment)"
                              (current-continuation-marks))))
    (set-box! supply (sub1 left))))

(define (shift t amount [cutoff 0])
  (let recur ([t t] [cutoff cutoff])
    (tick!)
    (match t
      [(Var i) (if (>= i cutoff) (Var (+ i amount)) t)]
      [(Pi a b) (Pi (recur a cutoff) (recur b (add1 cutoff)))]
      [(Sigma a b) (Sigma (recur a cutoff) (recur b (add1 cutoff)))]
      [(Split p m k) (Split (recur p cutoff)
                            (recur m (add1 cutoff))
                            (recur k (+ cutoff 2)))]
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
      [(Var i) (cond [(= i depth) (shift replacement depth)]
                     [(> i depth) (Var (sub1 i))]
                     [else t])]
      [(Pi a b) (Pi (recur a depth) (recur b (add1 depth)))]
      [(Sigma a b) (Sigma (recur a depth) (recur b (add1 depth)))]
      [(Split p m k) (Split (recur p depth)
                            (recur m (add1 depth))
                            (recur k (+ depth 2)))]
      [(Lam b) (Lam (recur b (add1 depth)))]
      [(App f a) (App (recur f depth) (recur a depth))]
      [(Pack a b) (Pack (recur a depth) (recur b depth))]
      [_ t])))

;; Reveal supplies closed checked bodies for transparent globals only.
(define (weak-head t reveal)
  (tick!)
  (match t
    [(Global id _) (define body (reveal id))
                   (if body (weak-head body reveal) t)]
    [(App f a)
     (match (weak-head f reveal)
       [(Lam b) (weak-head (instantiate b a) reveal)]
       [head (App head a)])]
    [(Split p m k)
     (match (weak-head p reveal)
       ;; Keep x in scope while substituting for y, then remove x.
       [(Pack a b) (weak-head (instantiate (instantiate k (shift b 1)) a) reveal)]
       [head (Split head m k)])]
    [_ t]))

(define (normalize t reveal)
  (define (walk t) (normalize t reveal))
  (match (weak-head t reveal)
    [(Sigma a b) (Sigma (walk a) (walk b))]
    [(Pack a b) (Pack (walk a) (walk b))]
    [(Split p m k) (Split (walk p) (walk m) (walk k))]
    [(Pi a b) (Pi (walk a) (walk b))]
    [(Lam b) (Lam (walk b))]
    [(App f a) (App (walk f) (walk a))]
    [head head]))

;; Names of binders are absent, opaque atoms retain signature identities.
(define (convertible? a b reveal)
  (equal? (normalize a reveal) (normalize b reveal)))
