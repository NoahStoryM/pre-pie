#lang racket/base
(require racket/match racket/list "../../../main.rkt")
(provide compile-export)

;; This experiment only observes fully elaborated, normalized pure terms.
;; The returned indices describe an ordered flattening, NOT a cast between
;; carriers with identical layouts. Word inputs stand for opaque word atoms.
(define (unsupported kind t)
  (error 'compile-export "unsupported ~a: ~s" kind t))

(define (anchor-type? t)
  (match t
    [(list 'Pi (list (list (? symbol?) ': 'Word)) 'Word) #t]
    [_ #f]))

(define (anchor-value? t)
  (match t
    [(list 'lambda (list (? symbol? x)) (? symbol? y)) (eq? x y)]
    [_ #f]))

(define (shape t)
  (match t
    ['Word 'word]
    [(list 'Sigma
           (list (list (? symbol? x) ': (? anchor-type?)))
           (list 'Id (? anchor-type?) (? anchor-value?) (? symbol? y)))
     #:when (eq? x y)
     'zero]
    [(list 'Sigma (list (list (? symbol?) ': a)) b)
     ;; Since this recursion never takes free variables as types, the other
     ;; accepted Sigma cases have no dependence on their preceding binders.
     (list 'product (shape a) (shape b))]
    [_ (unsupported 'carrier t)]))

;; Keep the value tree, including zero-slot leaves, separate from slots.
(struct word (index) #:transparent)
(struct zero () #:transparent)
(struct product (left right) #:transparent)
(define (slots-of s v)
  (match* (s v)
    [('word (word n)) (list n)]
    [('zero (zero)) '()]
    [((list 'product a b) (product x y)) (append (slots-of a x) (slots-of b y))]
    [(_ _) (unsupported 'shape-mismatch (list s v))]))

(define (lower normal arg input-shape output-shape)
  (define next 0)
  (define (symbolic s)
    (match s
      ['word (begin0 (word next) (set! next (add1 next)))]
      ['zero (zero)]
      [(list 'product a b) (product (symbolic a) (symbolic b))]))
  (define (interp t env [expected #f])
    (define v
      (match t
        [(? symbol? x)
         (hash-ref env x (lambda () (unsupported 'retained-reference x)))]
        [(list 'pack (? anchor-value?) 'refl)
         (unless (equal? expected 'zero) (unsupported 'non-Null-payload t))
         (zero)]
        [(list 'pack a b)
         (match expected
           [(list 'product left right)
            (product (interp a env left) (interp b env right))]
           [_ (unsupported 'unrepresented-pack t)])]
        [(list 'split p (list _ result) (list (list x y) body))
         ;; Match the full scrutinee, never skip it when the output is empty.
         (define split-shape (shape result))
         (match (interp p env)
           [(product left right)
            (interp body (hash-set (hash-set env x left) y right) split-shape)]
           [_ (unsupported 'nonproduct-scrutinee t)])]
        [_ (unsupported 'retained-residual t)]))
    (when expected (void (slots-of expected v)))
    v)
  (define root (symbolic input-shape))
  (define slots (slots-of output-shape (interp normal (hasheq arg root) output-shape)))
  (values next (length slots) slots))

(define (compile-export path entry domain codomain reference certificate)
  (for ([name (in-list (list entry reference certificate))])
    (unless (symbol? name) (raise-argument-error 'compile-export "symbol?" name)))
  (define p (read-program-file path))
  (define signature (list '-> domain codomain))
  (define normalized (normal-expression p entry signature))
  (void (normal-expression p reference signature))
  (define input (gensym 'input))
  (define law (list 'Pi (list (list input ': domain))
                    (list 'Id codomain (list entry input) (list reference input))))
  (void (normal-expression p certificate law))
  (define input-shape (shape (normal-expression p domain 'U)))
  (define output-shape (shape (normal-expression p codomain 'U)))
  (match normalized
    [(list 'lambda (list (? symbol? arg)) body) (lower body arg input-shape output-shape)]
    [_ (unsupported 'retained-export normalized)]))
