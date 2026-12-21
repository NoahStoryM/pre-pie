#lang racket/base
(require racket/match "core.rkt" "normalize.rkt")
(provide (struct-out exn:fail:pre-pie) elaborate check-closed add-declaration
         lookup-declaration reveal-of (struct-out binding))

(struct exn:fail:pre-pie exn:fail (source) #:transparent)
(define (reject stx fmt . args)
  (raise (exn:fail:pre-pie
          (format "~a:~a:~a: ~a"
                  (or (syntax-source stx) 'input)
                  (or (syntax-line stx) "?")
                  (or (syntax-column stx) "?")
                  (apply format fmt args))
          (current-continuation-marks) stx)))
(struct binding (id name type body transparent?) #:transparent)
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
(define reserved '(U Word Pair Pi Π lambda λ -> → ann : define define-opaque))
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
    [(list (? (lambda (k) (memq (syntax-e k) '(Pi Π)))) groups body)
     (define declarations (stx-list groups))
     (when (null? declarations) (reject s "Pi needs at least one binder"))
     (define parsed
       (for/list ([b (in-list declarations)])
         (match (stx-list b)
           [(list x colon a)
            (unless (eq? (syntax-e colon) ':) (reject b "expected [name : type]"))
            (cons x a)]
           [_ (reject b "expected [name : type]")])))
     (distinct (map car parsed))
     (list 'pi parsed body)]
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
      [(eq? name (caar ctx))
       (values (Var i) (shift (cdar ctx) (add1 i)))]
      [else (find (cdr ctx) (add1 i))])))

(define (large-max a b) (if (or (eq? a 'large) (eq? b 'large)) 'large 'small))
(define (form s sig ctx)
  (define (check-formed parts ctx)
    (match parts
      [(list 'tail t) (form t sig ctx)]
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
      [(list 'pi declarations body)
       (let loop ([ds declarations] [ctx ctx])
         (cond [(null? ds) (form body sig ctx)]
               [else
                (define b (car ds))
                (define-values (at as) (form (cdr b) sig ctx))
                (define-values (bt bs)
                  (loop (cdr ds) (cons (cons (syntax-e (car b)) at) ctx)))
                (values (Pi at bt) (large-max as bs))]))]))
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
    [(symbol? d) (name-of s) (infer-name s sig ctx)]
    [else
     (match (stx-list s)
       [(list (? (lambda (k) (eq? (syntax-e k) 'Pair))) a b)
        (values (Pair (check a (Univ) sig ctx) (check b (Univ) sig ctx)) (Univ))]
       [(list (? (lambda (k) (eq? (syntax-e k) 'ann))) e a)
        (define-values (term sort) (form a sig ctx))
        (values (check e term sig ctx) term)]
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

(define (check s expected sig ctx)
  (match (and (pair? (syntax-e s)) (stx-list s))
    [(list (? (lambda (k) (memq (syntax-e k) '(lambda λ)))) names body)
     (define arguments (stx-list names))
     (when (null? arguments) (reject s "lambda needs at least one binder"))
     (distinct arguments)
     (let loop ([args arguments] [a expected] [ctx ctx])
       (cond [(null? args) (check body a sig ctx)]
             [else
              (match (weak-head a (reveal-of sig))
                [(Pi domain range)
                 (Lam (loop (cdr args) range
                            (cons (cons (syntax-e (car args)) domain) ctx)))]
                [_ (reject (car args) "lambda requires a Pi type")])]))]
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
             sym)]
    [(_ _) (reject annotation "expected (: name type) followed by a definition")]))

(define (elaborate forms)
  (let loop ([forms forms] [sig empty-sig] [names '()])
    (match forms
      ['() (values sig (reverse names))]
      [(list lonely) (reject lonely "annotation has no definition")]
      [(list* annotation definition rest)
       (define-values (next name) (add-declaration sig annotation definition))
       (loop rest next (cons name names))])))
