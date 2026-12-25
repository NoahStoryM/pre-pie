#lang racket/base
(require racket/match racket/list "core.rkt" "evidence.rkt" "scoped-evidence.rkt")
(require (only-in "evidence-source.rkt" exn:fail:pre-pie exn:fail:pre-pie? exn:fail:pre-pie-source binding binding-id binding-name binding-type binding-body binding-transparent?))
(provide elaborate/evidence check-closed check-open
         lookup-declaration reveal-of)
;; Isolated copy of frozen private/check.rkt. Parser and judgment choices are unchanged.
;; Differences: retain introduction evidence, transport evidence through substitution,
;; capture checked declaration body before opacity hides it.

(define (reject stx fmt . args)
  (raise (exn:fail:pre-pie
          (format "~a:~a:~a: ~a"
                  (or (syntax-source stx) 'input)
                  (or (syntax-line stx) "?")
                  (or (syntax-column stx) "?")
                  (apply format fmt args))
          (current-continuation-marks) stx)))
;; Source-only local definitions do not occupy a de Bruijn binder slot.
(struct local-def (term type) #:transparent)
;; Signature is immutable. Every context extension preserves the earlier
;; entered globals. A separate identity map prevents confusing identity and name.
(struct signature (names identities))
(define empty-sig (signature (hasheq) (hasheq)))
(define (lookup-declaration sig name)
  (hash-ref (signature-names sig) name #f))
(define ((reveal-of sig) id)
  (define entry (hash-ref (signature-identities sig) id #f))
  (and entry (binding-transparent? entry) (binding-body entry)))

(define (stx-list s) (or (syntax->list s) (reject s "expected a proper list")))
(define reserved '(U Word Pair Pi Π Sigma Σ pack cons split car cdr Id refl J lambda λ -> → ann : define define-opaque #%local-definitions))
(define (name-of s)
  (define d (syntax-e s))
  (if (and (symbol? d) (not (memq d reserved)))
      d (reject s "expected a non-reserved name")))
(define (distinct ss)
  (define seen (make-hasheq))
  (for ([s (in-list ss)])
    (define x (name-of s))
    (when (hash-has-key? seen x) (reject s "duplicate binder ~a" x))
    (hash-set! seen x #t)))

;; The reader grammar is intentionally plain. These rewrites happen before
;; the trusted term is formed and introduce only unreachable fresh names.
(define (form* s)
  (match (and (pair? (syntax-e s)) (stx-list s))
    [(list (? (lambda (k) (memq (syntax-e k) '(Pi Π Sigma Σ))) k) groups body)
     (define constructor (if (memq (syntax-e k) '(Pi Π)) Pi Sigma))
     (define declarations (stx-list groups))
     (when (null? declarations) (reject s "Pi and Sigma need at least one binder"))
     (define parsed
       (for/list ([b (in-list declarations)])
         (match (stx-list b)
           [(list x colon a)
            (unless (eq? (syntax-e colon) ':) (reject b "expected [name : type]"))
            (cons x a)]
           [_ (reject b "expected [name : type]")])))
     (distinct (map car parsed))
     (list 'binder constructor parsed body)]
    [(list (? (lambda (k) (eq? (syntax-e k) 'Pair))) a b)
     ;; The second operand cannot refer to the fresh introduced binder.
     (list 'binder Sigma (list (cons (datum->syntax s (gensym 'unused)) a)) b)]
    [(list (? (lambda (k) (eq? (syntax-e k) 'Id))) a l r)
     (list 'identity a l r)]
    [(list (? (lambda (k) (memq (syntax-e k) '(-> →)))) items ...)
     (unless (pair? items) (reject s "arrow needs a result type"))
     (let split ([items items])
       (if (null? (cdr items))
           (list 'tail (car items))
           (list 'arrow (car items) (split (cdr items)))))]
    [_ (list 'again s)]))

(define (infer-name s sig ctx)
  (define name (syntax-e s))
  (let find ([ctx ctx] [i 0])
    (cond
      [(null? ctx)
       (define entry (lookup-declaration sig name))
       (unless entry (reject s "unbound name ~a" name))
       (values (Global (binding-id entry) name) (binding-type entry))]
      [(local-def? (cdar ctx))
       (define entry (cdar ctx))
       (if (eq? name (caar ctx))
           (values (shift (local-def-term entry) i) (shift (local-def-type entry) i))
           (find (cdr ctx) i))]
      [(eq? name (caar ctx))
       (values (Var i) (shift (cdar ctx) (add1 i)))]
      [else (find (cdr ctx) (add1 i))])))
;; All RHSs in a group use the same outer scope. They are checked even
;; if ignored. A sequential group is represented by nesting groups.
(define (local-entries group sig ctx)
  (define bindings (stx-list group))
  (define pairs
    (for/list ([b bindings])
      (match (stx-list b)
        [(list x rhs)
         (define key (name-of x))
         (define-values (value type) (infer rhs sig ctx))
         (cons key (local-def value type))]
        [_ (reject b "bad internal local definition")])))
  (unless (= (length pairs) (length (remove-duplicates (map car pairs))))
    (reject group "duplicate internal local definition"))
  pairs)
;; Preserve original RHS checks in the erased Core as dummy beta redexes.
;; This is not an abstract check of the body before substituting a value.
(define (local-wrap entries term type)
  (for/fold ([value term]) ([p (in-list (reverse entries))])
    (define entry (cdr p))
    (App (Ann (Lam (shift value 1)) (Pi (local-def-type entry) (shift type 1)))
         (local-def-term entry))))

(define (large-max a b) (if (or (eq? a 'large) (eq? b 'large)) 'large 'small))
(define (form s sig ctx)
  (define (check-formed parts ctx)
    (match parts
      [(list 'tail t) (form t sig ctx)]
      [(list 'identity a l r)
       (define-values (carrier sort) (form a sig ctx))
       (values (Id carrier (check l carrier sig ctx) (check r carrier sig ctx)) sort)]
      [(list 'again t)
       (cond
         [(eq? (syntax-e t) 'U) (values (Univ) 'large)]
         [else
          (define-values (term type) (infer-ordinary t sig ctx))
          (unless (convertible? type (Univ) (reveal-of sig))
            (reject t "not a type: ~s" (syntax->datum t)))
          (values term 'small)])]
      [(list 'arrow a rest)
       (define-values (at as) (form a sig ctx))
       (define-values (bt bs) (check-formed rest (cons (cons (gensym) at) ctx)))
       (values (Pi at bt) (large-max as bs))]
      [(list 'binder constructor declarations body)
       (let loop ([ds declarations] [ctx ctx])
         (cond [(null? ds) (form body sig ctx)]
               [else
                (define b (car ds))
                (define-values (at as) (form (cdr b) sig ctx))
                (define-values (bt bs)
                  (loop (cdr ds) (cons (cons (syntax-e (car b)) at) ctx)))
                (values (constructor at bt) (large-max as bs))]))]))
  (check-formed (form* s) ctx))

(define (infer s sig ctx)
  (match (form* s)
    [(list 'again t) #:when (eq? t s) (infer-ordinary s sig ctx)]
    [_
     (define-values (term sort) (form s sig ctx))
     (unless (eq? sort 'small) (reject s "large type is not an inhabitant of U"))
     (values term (Univ))]))

(define (infer-ordinary s sig ctx)
  (define d (syntax-e s))
  (cond
    [(eq? d 'Word) (values (Word) (Univ))]
    [(eq? d 'U) (reject s "U is a large type, not an inhabitant of U")]
    [(eq? d 'refl) (reject s "refl needs an Id type to check against")]
    [(symbol? d) (name-of s) (infer-name s sig ctx)]
    [else
     (match (stx-list s)
       [(list (? (lambda (k) (eq? (syntax-e k) '#%local-definitions))) group body)
        (define entries (local-entries group sig ctx))
        (define-values (value type) (infer body sig (append entries ctx)))
        (values (local-wrap entries value type) type)]
       [(list (? (lambda (k) (memq (syntax-e k) '(pack cons)))) _ _)
        (reject s "pack needs a Sigma type to check against")]
       [(list (? (lambda (k) (eq? (syntax-e k) 'J))) q motive k)
        (define-values (proof type) (infer q sig ctx))
        (match (weak-head type (reveal-of sig))
          [(Id a left right)
           (match (stx-list motive)
             [(list y p c)
              (distinct (list y p))
              (define p-type (Id (shift a 1) (shift left 1) (Var 0)))
              (define-values (motive sort)
                (form c sig (list* (cons (name-of p) p-type)
                                   (cons (name-of y) a) ctx)))
              (define branch (check k (instantiate-two motive left (Ann (Refl) (Id a left left))) sig ctx))
              (values (J proof motive branch) (instantiate-two motive right proof))]
             [_ (reject motive "expected (endpoint-name proof-name motive-type)")])]
          [_ (reject q "J scrutinee does not have an Id type")])]
       [(list (? (lambda (k) (eq? (syntax-e k) 'split))) p motive clause)
        (define-values (scrutinee type domain range) (infer-pair p sig ctx))
        (match* ((stx-list motive) (stx-list clause))
          [((list z c) (list xy body))
           (match (stx-list xy)
             [(list x y)
              (distinct (list x y))
              (define-values (motive sort)
                (form c sig (cons (cons (name-of z) type) ctx)))
              (define expected
                (instantiate (shift motive 2 1)
                   (Ann (Pack (Var 1) (Var 0)) (shift type 2))))
              (define branch
                (check body expected sig
                       (list* (cons (name-of y) range)
                              (cons (name-of x) domain) ctx)))
              (values (Split scrutinee motive branch)
                      (instantiate motive scrutinee))]
             [_ (reject xy "expected (first-name second-name)")])]
          [(_ _) (reject s "expected (split pair (z motive-type) ((x y) branch))")])]
       [(list (? (lambda (k) (memq (syntax-e k) '(car cdr))) k) p)
        (define-values (scrutinee type domain range) (infer-pair p sig ctx))
        (define first (project-first scrutinee domain))
        (cond [(eq? (syntax-e k) 'car) (values first domain)]
              [else
               ;; Motive over z is B[car(z)/x]; preserve x while weakening B.
               (define motive
                 (instantiate (shift range 1 1)
                              (project-first (Var 0) (shift domain 1))))
               (values (Split scrutinee motive (Var 0))
                       (instantiate range first))])]
       [(list (? (lambda (k) (eq? (syntax-e k) 'ann))) e a)
        (define-values (term sort) (form a sig ctx))
        (values (Ann (check e term sig ctx) term) term)]
       [(list (? (lambda (k) (memq (syntax-e k) '(lambda λ)))) _ _)
        (reject s "lambda needs a Pi type to check against")]
       [(cons f (and args (cons _ _)))
        (define-values (fun type) (infer f sig ctx))
        (for/fold ([fun fun] [type type]) ([a (in-list args)])
          (match (weak-head type (reveal-of sig))
            [(Pi domain range)
             (define arg (check a domain sig ctx))
             (values (App fun arg) (instantiate range arg))]
            [_ (reject f "application operator does not have a Pi type")]))]
       [_ (reject s "expected a term or a nonempty application")])]))

;; The projections elaborate to the same scoped split expression.
(define (infer-pair s sig ctx)
  (define-values (term type) (infer s sig ctx))
  (match (weak-head type (reveal-of sig))
    [(Sigma domain range) (values term type domain range)]
    [_ (reject s "scrutinee does not have a Sigma type")]))
(define (project-first p domain) (Split p (shift domain 1) (Var 1)))

(define (check s expected sig ctx)
  (match (and (pair? (syntax-e s)) (stx-list s))
    [(list (? (lambda (k) (eq? (syntax-e k) '#%local-definitions))) group body)
     (define entries (local-entries group sig ctx))
     (local-wrap entries (check body expected sig (append entries ctx)) expected)]
    [(list (? (lambda (k) (memq (syntax-e k) '(lambda λ)))) names body)
     (define arguments (stx-list names))
     (when (null? arguments) (reject s "lambda needs at least one binder"))
     (distinct arguments)
     (let loop ([args arguments] [a expected] [ctx ctx])
       (cond [(null? args) (check body a sig ctx)]
             [else
              (match (weak-head a (reveal-of sig))
                [(Pi domain range)
                 (Ann (Lam (loop (cdr args) range
                            (cons (cons (syntax-e (car args)) domain) ctx))) a)]
                [_ (reject (car args) "lambda requires a Pi type")])]))]
    [(list (? (lambda (k) (memq (syntax-e k) '(pack cons)))) a b)
     (match (weak-head expected (reveal-of sig))
       [(Sigma domain range)
        (define first (check a domain sig ctx))
        (Ann (Pack first (check b (instantiate range first) sig ctx)) expected)]
       [_ (reject s "pack requires a Sigma type")])]
    [_ #:when (eq? (syntax-e s) 'refl)
     (match (weak-head expected (reveal-of sig))
       [(Id _ left right)
        (unless (convertible? left right (reveal-of sig))
          (reject s "refl requires definitionally equal endpoints"))
        (Ann (Refl) expected)]
       [_ (reject s "refl requires an Id type")])]
    [_
     (define-values (term actual) (infer s sig ctx))
     (unless (convertible? actual expected (reveal-of sig))
       (reject s "type mismatch: ~s" (syntax->datum s)))
     term]))

(define (check-closed term type sig)
  (define-values (a sort) (form type sig '()))
  (values (check term a sig '()) a))

(define (add-declaration sig annotation definition)
  (match* ((stx-list annotation) (stx-list definition))
    [((list colon id type) (list define-word lhs source-body))
     (define kind (syntax-e define-word))
     (unless (and (eq? (syntax-e colon) ':) (memq kind '(define define-opaque)))
       (reject definition "expected an annotated definition"))
     (define-values (binding-id-stx body)
       (if (pair? (syntax-e lhs))
           (match (stx-list lhs)
             [(list name first-arg more-args ...)
              (values name (quasisyntax/loc definition
                             (lambda ((unsyntax first-arg) (unsyntax-splicing more-args))
                               (unsyntax source-body))))]
             [_ (reject lhs "function definition needs at least one parameter")])
           (values lhs source-body)))
     (define sym (name-of id))
     (unless (eq? sym (name-of binding-id-stx))
       (reject definition "definition does not match annotation ~a" sym))
     (when (lookup-declaration sig sym)
       (reject id "duplicate declaration ~a" sym))
     (define-values (term a) (check-closed body type sig))
     (define identity (gensym sym))
     (define entry
       (binding identity sym a (and (eq? kind 'define) term) (eq? kind 'define)))
     (values (signature (hash-set (signature-names sig) sym entry)
                        (hash-set (signature-identities sig) identity entry))
             sym (Decl identity sym a term (eq? kind 'define)))]
    [(_ _) (reject annotation "expected (: name type) followed by a definition")]))

(define (elaborate/evidence forms)
  (let loop ([forms forms] [sig empty-sig] [decls '()])
    (match forms
      ['() (values sig (reverse decls))]
      [(list lonely) (reject lonely "annotation has no definition")]
      [(list* annotation definition rest)
       (define-values (next name decl) (add-declaration sig annotation definition))
       (loop rest next (cons decl decls))])))

;; Experimental open source query. Telescope entries are (name type-syntax)
;; oldest first; each type is formed in its prefix.
(define (check-open telescope term expected sig)
  (define-values (ctx raw-context)
    (for/fold ([ctx '()] [types '()]) ([item (in-list telescope)])
      (match item
        [(list name type)
         (define-values (a sort) (form type sig ctx))
         (values (cons (cons (name-of name) a) ctx) (cons a types))])))
  (define-values (a sort) (form expected sig ctx))
  (values (check term a sig ctx) a (reverse raw-context)))
