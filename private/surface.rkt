#lang racket/base
(require racket/list
         (only-in "../elaborator.rkt" check-source verify-source)
         (for-syntax racket/base racket/list racket/match syntax/apply-transformer))
(provide (rename-out [pie-module-begin #%module-begin])
         require provide rename-in rename-out prefix-in only-in all-from-out submod file
         define-syntax-rule refl
         (rename-out [null-type Null] [null-value null]
                     [pie-List List] [pie-List* List*] [pie-list list] [pie-list* list*]
                     [pie-pair cons*] [pie-first car*] [pie-second cdr*]
                     [pie-cons cons] [pie-car car] [pie-cdr cdr] [pie-Pairof Pairof]))

;; A binding is a checked graph node and its private canonical stock name.
;; Only native binding origins registered by imports can enter the resolver.
(struct unit (deps forms))
(struct term (unit key))
(define (initialize imports replacements keys forms)
  (unless (andmap term? imports) (error 'pre-pie "not a checked term import"))
  (define names (make-hasheq (map cons replacements (map term-key imports))))
  (define (replace s)
    (cond [(identifier? s) (datum->syntax s (hash-ref names (syntax-e s) (syntax-e s)) s s)]
          [(syntax->list s) => (lambda (ps) (datum->syntax s (map replace ps) s s))]
          [else s]))
  (define next (unit (remove-duplicates (map term-unit imports) eq?) (map replace forms)))
  (define seen (make-hasheq))
  (define (collect u)
    (cond [(hash-ref seen u #f) '()]
          [else (hash-set! seen u #t)
                (append (append-map collect (unit-deps u)) (unit-forms u))]))
  (define all (collect next))
  (define source (check-source all #:budget 100000000))
  (when (equal? (getenv "PREPIE_VERIFY_SOURCE") "1")
    (verify-source source #:producer-budget 100000000 #:verification-budget 100000000 #:comparison-budget 100000000)
    (when (equal? (getenv "PREPIE_PRINT_EXPANSION") "1")
      (displayln "PREPIE_INDEPENDENT_SOURCE_VERIFIED")))
  ;; Optional research trace of the *checked* serialized declaration closure.
  ;; The runner uses the last block (the requested module after its imports).
  (when (equal? (getenv "PREPIE_PRINT_EXPANSION") "1")
    ;; Serialize uninterned names by identity, not printed spelling, for
    ;; ordinary .pp replay. No claim of general module artifact identity.
    (define datums (map syntax->datum all))
    (define used (make-hasheq))
    (define (walk t f)
      (cond [(pair? t) (cons (walk (car t) f) (walk (cdr t) f))]
            [(symbol? t) (f t)]
            [else t]))
    (for ([d datums]) (walk d (lambda (x) (when (symbol-interned? x) (hash-set! used x #t)) x)))
    (define table (make-hasheq))
    (define counter 0)
    (define (rename x)
      (if (symbol-interned? x) x
          (hash-ref! table x
                     (lambda ()
                       (let loop ()
                         (define n (string->symbol (format "pp_serial_~a" counter)))
                         (set! counter (add1 counter))
                         (if (hash-ref used n #f) (loop)
                             (begin (hash-set! used n #t) n)))))))
    (displayln "PREPIE_CHECKED_SOURCE_BEGIN")
    (for ([d datums]) (write (walk d rename)) (newline))
    (displayln "PREPIE_CHECKED_SOURCE_END"))
  (map (lambda (key) (term next key)) keys))

;; Only this checked implementation uses the kernel's private introduction.
;; The public binding is an ordinary, transparent checked term descriptor.
(define refl-key (gensym 'refl))
(define refl
  (car (initialize '() '() (list refl-key)
                   (list (datum->syntax #f `(: ,refl-key (Pi ([A : U] [x : A]) (Id A x x))))
                         (datum->syntax #f `(define ,refl-key (lambda (A x) refl)))))))

;; Derived small contractible singleton, not a kernel primitive.
;; The anchor is the transparent identity function, so no Word inhabitant
;; or choice axiom is needed.
(define null-key (gensym 'Null))
(define null-value-key (gensym 'null))
(define null-terms
  (initialize '() '() (list null-key null-value-key)
    (list (datum->syntax #f `(: ,null-key U))
          (datum->syntax #f `(define ,null-key
              (Sigma ([f : (-> Word Word)])
                (Id (-> Word Word) (lambda (w) w) f))))
          (datum->syntax #f `(: ,null-value-key ,null-key))
          (datum->syntax #f `(define ,null-value-key (pack (lambda (w) w) refl))))))
(define null-type (car null-terms))
(define null-value (cadr null-terms))
;; Native hygienic macros: no new kernel syntax for variable arity.
;; Checked ordinary small-family constructor; its body uses existing pack.
(define pair-key (gensym 'cons*))
(define pie-pair
  (car (initialize '() '() (list pair-key)
                   (list (datum->syntax #f
                           `(: ,pair-key (Pi ([A : U] [a : A] [F : (-> A U)] [b : (F a)])
                                           (Sigma ([x : A]) (F x)))))
                         (datum->syntax #f `(define ,pair-key (lambda (A a F b) (pack a b))))))))
;; Small-family operations. All are transparent checked term descriptors.
(define first-key (gensym 'car*))
(define pie-first
  (car (initialize '() '() (list first-key)
         (list (datum->syntax #f
                 `(: ,first-key (Pi ([A : U] [F : (-> A U)] [p : (Sigma ([x : A]) (F x))]) A)))
               (datum->syntax #f
                 `(define ,first-key (lambda (A F p) (split p (z A) ((x y) x)))))))))
(define second-key (gensym 'cdr*))
(define pie-second
  (car (initialize (list pie-first) (list first-key) (list second-key)
         (list (datum->syntax #f
                 `(: ,second-key (Pi ([A : U] [F : (-> A U)] [p : (Sigma ([x : A]) (F x))])
                                     (F (,first-key A F p)))))
               (datum->syntax #f
                 `(define ,second-key (lambda (A F p)
                     (split p (z (F (,first-key A F z))) ((x y) y)))))))))
(define cons-key (gensym 'cons))
(define pie-cons
  (car (initialize (list pie-pair) (list pair-key) (list cons-key)
         (list (datum->syntax #f
                 `(: ,cons-key (Pi ([A : U] [a : A] [B : U] [b : B]) (Pair A B))))
               (datum->syntax #f
                 `(define ,cons-key (lambda (A a B b) (,pair-key A a (lambda (z) B) b))))))))
(define car-key (gensym 'car))
(define pie-car
  (car (initialize (list pie-first) (list first-key) (list car-key)
         (list (datum->syntax #f
                 `(: ,car-key (Pi ([A : U] [B : U] [p : (Pair A B)]) A)))
               (datum->syntax #f
                 `(define ,car-key (lambda (A B p) (,first-key A (lambda (z) B) p))))))))
(define cdr-key (gensym 'cdr))
(define pie-cdr
  (car (initialize (list pie-second) (list second-key) (list cdr-key)
         (list (datum->syntax #f
                 `(: ,cdr-key (Pi ([A : U] [B : U] [p : (Pair A B)]) B)))
               (datum->syntax #f
                 `(define ,cdr-key (lambda (A B p) (,second-key A (lambda (z) B) p))))))))
(define-syntax (pie-List* stx)
  (syntax-case stx ()
    [(_) (raise-syntax-error 'List* "expected at least the tail type" stx)]
    [(_ A) #'A]
    [(_ A B Bs ...) (syntax/loc stx (Pair A (pie-List* B Bs ...)))]
    [_ (raise-syntax-error 'List* "expected proper type sequence" stx)]))
;; Mark only the internally injected Null occurrence, never a textual
;; user occurrence. `like` preserves this property through resolution.
(define-for-syntax fixed-null-origin (gensym 'fixed-null-origin))
(define-syntax (pie-List stx)
  (syntax-case stx ()
    [(_ A ...) (with-syntax ([terminal (syntax-property #'null-type fixed-null-origin #t)])
                (syntax/loc stx (pie-List* A ... terminal)))]))
;; These are native bindings for syntax recognized by the mathematical
;; telescope compiler. The stubs reject usage outside that context.
(define-syntax (pie-list stx)
  (raise-syntax-error 'list "expected mathematical construction" stx))
(define-syntax (pie-list* stx)
  (raise-syntax-error 'list* "expected mathematical construction" stx))
(define-syntax-rule (pie-Pairof A B) (Pair A B))

(begin-for-syntax
  (define (list-mode op)
    (cond [(free-identifier=? op #'pie-list) 'fixed]
          [(free-identifier=? op #'pie-list*) 'explicit]
          [else #f]))
  (define atoms '(U Word))
  (define specials '(Pi Π Sigma Σ lambda λ J split Pair pack Id = -> → ann))
  (define (like s d) (datum->syntax s d s s))
  (define (fresh s) (like s (gensym (syntax-e s))))
  (define (local-ref x env)
    (for/or ([p env]) (and (bound-identifier=? x (car p)) (cdr p))))
  (define (global-ref x env)
    (for/or ([p env]) (and (free-identifier=? x (car p)) (cdr p))))
  (define (bind ids env at)
    (unless (and (andmap identifier? ids)
                 (not (check-duplicates ids bound-identifier=?))
                 (not (ormap (lambda (x) (memq (syntax-e x) (append atoms specials '(: #%refl Record make-record make-record/named get split-record with-record match match-define record imports require provide define define-opaque)))) ids)))
      (raise-syntax-error 'pre-pie "invalid or duplicate mathematical binders" at))
    (define fresh-ids (map fresh ids))
    (values fresh-ids (append (map cons ids fresh-ids) env)))
  ;; Every `_` occupies a real slot but offers no source name to resolve.
  ;; Other binders retain the existing duplicate policy.
  (define (abstract-bind ids env at)
    (define actual (map (lambda (x) (if (wildcard? x) (fresh x) x)) ids))
    (define-values (fresh-ids _) (bind actual env at))
    (define mappings
      (for/list ([x ids] [id fresh-ids] #:unless (wildcard? x)) (cons x id)))
    (values fresh-ids (append mappings env)))
  (define (groups s at)
    (define fs (syntax->list s))
    (unless fs (raise-syntax-error 'pre-pie "expected a proper telescope" at s))
    (for/list ([f fs])
      (syntax-case f ()
        [(name colon type)
         (and (identifier? #'name) (eq? (syntax-e #'colon) ':))
         (list #'name #'type)]
        [_ (raise-syntax-error 'pre-pie "expected [name : type]" at f)])))
  (struct schema (type-name ctor labels shape ids types) #:transparent)
  (define (record-info f)
    (match (syntax->list f)
      [(list head ctor gs flag name)
       #:when (and (eq? (syntax-e head) 'record)
                   (eq? (syntax-e flag) '#:type-name)
                   (identifier? ctor) (identifier? name))
       (when (free-identifier=? ctor name)
         (raise-syntax-error 'pre-pie "record constructor and #:type-name must differ" f name))
       (define fields (groups gs f))
       (define labels (map car fields))
       (define accessors
         (for/list ([label labels])
           (like ctor (string->symbol
                        (format "~a-~a" (syntax-e ctor) (syntax-e label))))))
       (values ctor name fields accessors)]
      [_ (raise-syntax-error 'pre-pie "expected (record constructor ([field : type] ...) #:type-name Type)" f)]))
  (define (schema-by-ctor id records)
    (for/or ([p records]) (and (free-identifier=? id (schema-ctor (cdr p))) (cdr p))))
  (define (namespace-ref x globals records)
    (or (memq (syntax-e x) '(Null null refl cons* car* cdr* cons car cdr List List* list list* Pairof _))
        (global-ref x globals) (global-ref x records)))
  (define (replace-identities stx mapping)
    (cond [(identifier? stx)
           (or (and (not (syntax-property stx fixed-null-origin))
                    (for/or ([p mapping])
                      (and (eq? (syntax-e stx) (syntax-e (car p))) (cdr p)))) stx)]
          [(syntax->list stx)
           => (lambda (ts) (like stx (map (lambda (t) (replace-identities t mapping)) ts)))]
          [else stx]))
  (define (projection stx value index)
    (like stx (list 'car
                 (for/fold ([p value]) ([_ (in-range index)])
                   (like stx (list 'cdr p))))))
  ;; Only body sequencing consisting of match-define and a final term is
  ;; supported; lower it to ordinary match before checked elaboration.
  (define (sequence-body forms at)
    (cond [(null? forms) (raise-syntax-error 'pre-pie "definition has no body" at)]
          [(null? (cdr forms)) (car forms)]
          [else
           (match (syntax->list (car forms))
             [(list op pat value)
              #:when (eq? (syntax-e op) 'match-define)
              (like at (list 'match value (list pat (sequence-body (cdr forms) at))))]
             [(list op pat value colon result)
              #:when (and (eq? (syntax-e op) 'match-define) (eq? (syntax-e colon) ':))
              (like at (list 'match value ': result (list pat (sequence-body (cdr forms) at))))]
             [_ (raise-syntax-error 'pre-pie "only leading match-define forms and one result are supported" at (car forms))])]))
  ;; Every explicitly typed lambda becomes the ordinary source ascription
  ;; of an untyped lambda. Its telescope is shared *as syntax*: during
  ;; compilation the Pi and lambda binders acquire independent fresh
  ;; identities, with the same lexical origins and the same scopes.
  (define (typed-abstraction-ascription where gs result bodies)
    ;; Preserve each separate group and its lexical scopes. Flattening
    ;; nested heads would reject a legitimate shadow or change which
    ;; earlier binder a domain refers to.
    (define-values (untyped type)
      (for/fold ([e (sequence-body bodies where)] [t result])
                ([g (in-list (reverse gs))])
        (define fields (groups g where))
        (values (like where (list 'lambda (map car fields) e))
                (like where (list 'Pi g t)))))
    (like where (list 'ann untyped type)))
  (define (typed-lambda-ascription expr)
    (match (syntax->list expr)
      [(list op gs colon result bodies ...)
       #:when (and (memq (syntax-e op) '(lambda λ))
                   (eq? (syntax-e colon) ':))
       (typed-abstraction-ascription expr (list gs) result bodies)]
      [_ #f]))
  ;; Recursively decompose only explicitly typed function headers. The
  ;; innermost named head contributes the first parameter group.
  (define (typed-head header at)
    (match (syntax->list header)
      [(cons (? identifier? name) fields)
       (values name (list (like header fields)))]
      [(cons inner fields)
       (define-values (name gs) (typed-head inner at))
       (values name (append gs (list (like header fields))))]
      [_ (raise-syntax-error 'pre-pie "expected annotated function header" at header)]))
  (define (ascription-parts expr)
    (match (syntax->list expr)
      [(list op e t) #:when (eq? (syntax-e op) 'ann) (list e t)]
      [_ #f]))
  ;; Explicitly typed definitions all become the SAME ordered declaration
  ;; pair consumed by checked-body. Extracting a source ascription here is
  ;; not type inference: BOTH its original term and type still undergo the
  ;; stock source checker, and opaque bodies are checked before sealing.
  (define (ascribed-definition f op name ascribed)
    (match-define (list e t) (ascription-parts ascribed))
    (list (like f (list ': name t))
          (like f (list op name e))))
  (define (lower-top f [has-annotation? #f])
    (match (syntax->list f)
      [(list op header colon result bodies ...)
       #:when (and (memq (syntax-e op) '(define define-opaque))
                   (eq? (syntax-e colon) ':))
       (cond
         [(identifier? header)
          (unless (= (length bodies) 1)
            (raise-syntax-error 'pre-pie "annotated variable definition needs one expression" f))
          (ascribed-definition f op header (like f (list 'ann (car bodies) result)))]
         [else
          (define-values (fn gs) (typed-head header f))
          (ascribed-definition f op fn (typed-abstraction-ascription f gs result bodies))])]
      [(list op (? identifier? name) e)
       #:when (and (memq (syntax-e op) '(define define-opaque))
                   (not has-annotation?))
       (define a (or (typed-lambda-ascription e)
                     (and (ascription-parts e) e)))
       (if a (ascribed-definition f op name a) (list f))]
      [(list op header bodies ...)
       #:when (and (memq (syntax-e op) '(define define-opaque)) (> (length bodies) 1))
       (list (like f (list op header (sequence-body bodies f))))]
      [_ (list f)]))
  ;; A deliberately syntactic, bounded expected-result adapter. It does not
  ;; normalize types or guess a motive. A direct declaration can reuse its
  ;; result annotation when the visible Pi binders match the lambda binders.
  ;; Otherwise the caller supplies an ordinary : Result annotation.
  (define (mentions-any? t xs)
    (cond [(identifier? t) (ormap (lambda (x) (bound-identifier=? t x)) xs)]
          [(syntax->list t) => (lambda (ts) (ormap (lambda (v) (mentions-any? v xs)) ts))]
          [else #f]))
  (define (wildcard? id) (and (identifier? id) (eq? (syntax-e id) '_)))
  (define (list-pattern? pat)
    (match (syntax->list pat)
      [(cons op _) (and (identifier? op) (free-identifier=? op #'pie-list))]
      [_ #f]))
  ;; Private metadata only carries already elaborated types within this
  ;; expansion. It never bypasses checking. In particular no raw codomain is
  ;; re-expanded when adapting a match to a previously compiled signature.
  (define match-visible-origin (gensym 'match-visible-origin))
  (define match-compiled-result (gensym 'match-compiled-result))
  (define (visible-list-shape raw core shadowing)
    (match (syntax->list raw)
      [(cons (? identifier? op) ts)
       #:when (and (free-identifier=? op #'pie-List)
                   (not (mentions-any? op shadowing)))
       (cons (length ts) core)]
      [#f #:when (and (identifier? raw)
                      (free-identifier=? raw #'null-type)
                      (not (mentions-any? raw shadowing)))
       (cons 0 core)]
      [_ #f]))
  (define (compile-expected body raw core locals globals records
                            [fuel 10000] [visible '()])
    (when (zero? fuel) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" body))
    (define (plain b) (compile-term b locals globals records (sub1 fuel)))
    (define (prepare v)
      (syntax-property v match-visible-origin visible))
    (define (mark v)
      (syntax-property v match-compiled-result core))
    (match (syntax->list body)
      [(list op args inner)
       #:when (and (identifier? op) (memq (syntax-e op) '(lambda λ)))
       (define xs (syntax->list args))
       (define info
         (and xs (andmap identifier? xs)
              (match (list (syntax->list raw) (syntax->list core))
                [(list (list rt rg rc) (list ct cg cc))
                 #:when (and (memq (syntax-e rt) '(Pi Π))
                             (memq (syntax-e ct) '(Pi Π)))
                 (define fs (groups rg raw))
                 (define cs (groups cg core))
                 (and (= (length fs) (length xs) (length cs))
                      (andmap bound-identifier=? xs (map car fs))
                      (list rc cc fs cs))]
                [(list (list rt rts ... rc) (list ct cts ... cc))
                 #:when (and (memq (syntax-e rt) '(-> →))
                             (memq (syntax-e ct) '(-> →)))
                 (and (= (length xs) (length rts) (length cts))
                      ;; Arrow domain and codomain have already been
                      ;; resolved in the outer scope; equal spelling of
                      ;; a new lambda binder cannot capture their keys.
                      (list rc cc (map list xs rts) (map list xs cts)))]
                [_ #f])))
       ;; A raw zero-field Pi is definitionally its codomain and was
       ;; already eliminated when compiling the signature. An empty λ
       ;; contributes no bindings, so reuse the same compiled result.
       (define empty-pi-codomain
         (and (equal? xs '())
              (match (syntax->list raw)
                [(list rt rg rc)
                 #:when (and (memq (syntax-e rt) '(Pi Π))
                             (equal? (syntax->list rg) '()))
                 rc]
                [_ #f])))
       (cond
         [empty-pi-codomain
          (compile-expected inner empty-pi-codomain core locals globals records
                            (sub1 fuel) visible)]
         [(not info) (plain body)]
         [else
           (let ()
             (define-values (ids env) (abstract-bind xs locals body))
             (define raw-result (car info))
             (define core-result (cadr info))
             (define fields (caddr info))
             (define compiled-fields (cadddr info))
             (define dep? (memq (syntax-e (car (syntax->list raw))) '(Pi Π)))
             (define mappings
               (if dep? (map cons (map car compiled-fields) ids) '()))
             ;; A type from an outer scope stays scoped to its canonical
             ;; identities. Only shadowing of the scrutinee key hides a
             ;; saved shape. Preserve the raw-type conservative same-group
             ;; policy for dependent telescope fields only.
             (define inherited
               (filter (lambda (entry) (not (mentions-any? (car entry) xs))) visible))
             (define next-visible
               (append
                (filter values
                 (for/list ([x xs] [f fields] [cf compiled-fields] [i (in-naturals)]
                            #:unless (or (wildcard? x)
                                         (and dep? (mentions-any? (cadr f) (drop xs i)))))
                   (define shape (visible-list-shape (cadr f)
                       (replace-identities (cadr cf) (take mappings (if dep? i 0)))
                       (append (if dep? (take xs i) '()) (map car locals))))
                   (and shape (cons x shape))))
                inherited))
             (define result
               (compile-expected inner raw-result
                 (replace-identities core-result mappings) env globals records
                 (sub1 fuel) next-visible))
             (if (null? ids) result (like body (list op ids result))))])]
      [(list op schema value named branch)
       #:when (eq? (syntax-e op) 'with-record)
       (plain (like body (list op schema value named ': (mark raw) branch)))]
      [(list op value clause)
       #:when (eq? (syntax-e op) 'match)
       (plain (like body (list op (prepare value) ': (mark raw) clause)))]
      [(list op value marker result clause)
       #:when (and (eq? (syntax-e op) 'match) (eq? (syntax-e marker) ':))
       (plain (like body (list op (prepare value) marker result clause)))]
      [_ (plain body)]))

  (define (compile-term s locals globals records [fuel 10000])
    (when (zero? fuel) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" s))
    (define (go t [local locals] [global globals] [rs records])
      (compile-term t local global rs (sub1 fuel)))
    (define (names raw n)
      (define ids (syntax->list raw))
      (unless (and ids (= (length ids) n) (andmap identifier? ids))
        (raise-syntax-error 'pre-pie "bad binder group" s raw))
      ids)
    ;; Elaborate a fixed telescope pattern to nested split with a checked
    ;; motive, independently of record/List spelling.
    (define (emit-pattern shape value xs marker result body [anchor value])
      ;; An underscore is an irrefutable ignored binder, fresh per slot.
      (define actual-xs (map (lambda (x) (if (wildcard? x) (fresh x) x)) xs))
      (define-values (ids env) (bind actual-xs locals s))
      (define p0 (go value))
      (define body* (go body env))
      (define result* (or (syntax-property result match-compiled-result) (go result)))
      (define chosen
        (and (identifier? anchor)
             (not (syntax-property anchor fixed-null-origin))
             (or (local-ref anchor locals) (global-ref anchor globals))))
      (define (subst t replacement)
        (if chosen (replace-identities t (list (cons chosen replacement))) t))
      (define (pack-prefix prefix tail)
        (foldr (lambda (v acc) (like s (list 'pack v acc))) tail prefix))
      (define (as-record x) (like s (list 'ann x shape)))
      (define (descend scrutinee prefix rest)
        (cond
          [(null? rest)
           (define ignore (fresh (like s 'unused)))
           (like s (list (list 'ann (list 'lambda (list ignore) body*)
                                (list '-> shape (subst result* (as-record p0)))) scrutinee))]
          [else
           (define whole (fresh (like s 'whole)))
           (define head (car rest))
           (define tail (fresh (like s 'tail)))
           (define motive (subst result* (as-record (pack-prefix prefix whole))))
           (define branch
             (if (null? (cdr rest)) body*
                 (descend tail (append prefix (list head)) (cdr rest))))
           (like s (list 'split scrutinee (list whole motive)
                         (list (list head tail) branch)))]))
      (descend (as-record p0) '() ids))
    (define (compile-match raw-value marker result clause)
      (define visible (or (syntax-property raw-value match-visible-origin) '()))
      (define value (outer-expand raw-value (sub1 fuel)))
      (match (syntax->list clause)
        [(list pat body)
         (match (syntax->list pat)
           [(cons (? identifier? ctor) xs)
            (unless (andmap identifier? xs)
              (raise-syntax-error 'pre-pie "only irrefutable identifier field patterns supported" s pat))
            (when (local-ref ctor locals)
              (raise-syntax-error 'pre-pie "pattern constructor shadowed by local mathematical binding" s ctor))
            (define r (schema-by-ctor ctor records))
            (cond
              [r
               (unless (= (length xs) (length (schema-labels r)))
                 (raise-syntax-error 'pre-pie "record pattern arity" s pat))
               (emit-pattern (schema-shape r) value xs marker result body)]
              [(list-pattern? pat)
               (define vv (syntax->list value))
               (define saved (and (identifier? value) (local-ref value visible)))
               (cond
                 [saved
                  (unless (= (length xs) (car saved))
                    (raise-syntax-error 'pre-pie "List pattern arity" s pat))
                  (emit-pattern (cdr saved) value xs marker result body)]
                 [else
                  (define-values (plain ty)
                    (cond
                      [(and vv (= (length vv) 3) (eq? (syntax-e (car vv)) 'ann))
                       (values (cadr vv) (caddr vv))]
                      [(null? xs) (values value (like s (list #'pie-List)))]
                      [else (raise-syntax-error 'pre-pie "List pattern needs visible List type (or ann scrutinee (List ...))" s value)]))
                  (match (syntax->list ty)
                    [#f #:when (and (null? xs) (identifier? ty)
                                    (free-identifier=? ty #'null-type) (not (local-ref ty locals)))
                     (emit-pattern (go ty) plain xs marker result body value)]
                    [(cons (? identifier? list-op) types)
                     #:when (and (free-identifier=? list-op #'pie-List) (not (local-ref list-op locals)))
                     (unless (= (length xs) (length types))
                       (raise-syntax-error 'pre-pie "List pattern arity" s pat))
                     (emit-pattern (go ty) plain xs marker result body value)]
                    [_ (raise-syntax-error 'pre-pie "List pattern requires a visible List shape" s ty)])])]
              [else (raise-syntax-error 'pre-pie "unknown record/List constructor pattern" s ctor)])]
           [_ (raise-syntax-error 'pre-pie "expected record or List pattern" s pat)])]
        [_ (raise-syntax-error 'pre-pie "expected exactly one irrefutable pattern clause" s clause)]))
    ;; #63/#69: the native expansion of a prefix value determines binding
    ;; identity. All values remain in the call-site scope. Only subsequent
    ;; types use previously generated fresh Sigma identities.
    (define (outer-expand t left)
      (when (zero? left) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" t))
      (match (syntax->list t)
        [(cons (? identifier? op) _)
         ;; Same reserved-name rule as compile-term; native prefix expansion
         ;; must not make `_` a way around the anonymous-reference boundary.
         (when (wildcard? op)
           (raise-syntax-error 'pre-pie "anonymous binding `_` cannot be referenced" op))
         (when (eq? (syntax-e op) '#%refl)
           (raise-syntax-error 'pre-pie "private proof introduction" op))
         (define tr
           (and (not (local-ref op locals)) (not (global-ref op globals))
                (not (memq (syntax-e op) (append atoms specials '(Record make-record make-record/named get split-record with-record match))))
                (not (list-mode op))
                (syntax-local-value op (lambda () #f))))
         (if (procedure? tr)
             (outer-expand (syntax-local-apply-transformer tr op 'expression #f t) (sub1 left)) t)]
        [_ t]))
    (define (compile-list args mode)
      (unless (and (even? (length args))
                   (or (eq? mode 'fixed) (positive? (length args))))
        (raise-syntax-error 'pre-pie
          (if (eq? mode 'fixed) "list expects interleaved type/value pairs"
              "list* expects interleaved type/value pairs with an explicit tail") s))
      (define fixed? (eq? mode 'fixed))
      (define entries (if fixed? (append args (list #'null-type #'null-value)) args))
      (define types '())
      (define values '())
      (define binders '())
      (define mapping '())
      (for ([i (in-range 0 (length entries) 2)])
        (define t (list-ref entries i))
        (define raw (list-ref entries (add1 i)))
        (define prefix? (< (+ i 2) (length entries)))
        (define e (if prefix? (outer-expand raw (sub1 fuel)) raw))
        (define origin (and prefix? (identifier? e)
                            (not (syntax-property e fixed-null-origin))
                            (or (local-ref e locals) (global-ref e globals))))
        (set! types (append types (list (if (and fixed? (not prefix?))
                            (go t) ; protected synthetic Null, never map it
                            (replace-identities (go t) mapping)))))
        (set! values (append values (list (go e))))
        (when prefix?
          (define binder (fresh (if origin e (like e 'anonymous))))
          (set! binders (append binders (list binder)))
          ;; Repeated source identities are sequential shadows; front wins.
          (when origin (set! mapping (cons (cons origin binder) mapping)))))
      (define (sigma id t body) (like s (list 'Sigma (list (list id ': t)) body)))
      (define (construct x y) (like s (list 'pack x y)))
      (define ty (foldr sigma (last types) binders (drop-right types 1)))
      (define val (foldr construct (last values) (drop-right values 1)))
      (like s (list 'ann val ty)))
    (cond
      [(identifier? s)
       (when (wildcard? s)
         (raise-syntax-error 'pre-pie "anonymous binding `_` cannot be referenced" s))
       (when (eq? (syntax-e s) '#%refl)
         (raise-syntax-error 'pre-pie "private proof introduction" s))
       (or (and (memq (syntax-e s) atoms) s)
           (let ([v (or (local-ref s locals) (global-ref s globals))])
             (and v (like s (syntax-e v))))
           (let ([r (global-ref s records)]) (and r (schema-shape r)))
           (raise-syntax-error 'pre-pie "unbound mathematical name" s))]
      [else
       (match (syntax->list s)
         [(cons op rest)
          (define head (syntax-e op))
          (when (wildcard? op)
            (raise-syntax-error 'pre-pie "anonymous binding `_` cannot be referenced" op))
          (when (eq? head '#%refl)
            (raise-syntax-error 'pre-pie "private proof introduction" s))
          ;; Invoke native syntax transformers with Racket's introduction scope.
          (define transformer
            (and (identifier? op)
                 (not (local-ref op locals)) (not (global-ref op globals))
                 (not (memq head (append atoms specials '(Record make-record make-record/named get split-record with-record match))))
                 (syntax-local-value op (lambda () #f))))
          (cond
            [(and (identifier? op) (not (local-ref op locals)) (not (global-ref op globals))
                  (list-mode op))
             (compile-list rest (list-mode op))]
            [(procedure? transformer)
             (go (syntax-local-apply-transformer transformer op 'expression #f s))]
            [else
             (match (cons head rest)
               [(list (or 'Pi 'Π 'Sigma 'Σ) g body)
                (define fields (groups g s))
                (define-values (ids env) (abstract-bind (map car fields) locals s))
                (define nested
                  (for/list ([field fields] [id ids] [i (in-naturals)])
                    (like (car field) (list id ': (go (cadr field)
                                                   (append (filter (lambda (entry) (not (wildcard? (car entry))))
                                                                   (take (map cons (map car fields) ids) i))
                                                           locals))))))
                (if (null? fields) (go body env)
                    (like s (list op nested (go body env))))]
               [(list (or 'lambda 'λ) _ colon _ _ ...)
                #:when (eq? (syntax-e colon) ':)
                (go (typed-lambda-ascription s))]
               [(list (or 'lambda 'λ) params body)
                (define-values (ids env) (abstract-bind (or (syntax->list params)
                                                    (raise-syntax-error 'pre-pie "expected parameters" s))
                                                locals s))
                (if (null? ids) (go body env)
                    (like s (list op ids (go body env))))]
               [(list (or 'split 'J) p motive branch)
                (define mm (or (syntax->list motive) '()))
                (define n (if (eq? head 'split) 1 2))
                (unless (= (length mm) (add1 n)) (raise-syntax-error 'pre-pie "bad motive" s motive))
                (define-values (ids env) (bind (take mm n) locals s))
                (define b
                  (cond [(eq? head 'J) (go branch)]
                        [else
                         (match (syntax->list branch)
                           [(list args body)
                            (define-values (xs env*) (bind (names args 2) locals s))
                            (like branch (list xs (go body env*)))]
                           [_ (raise-syntax-error 'pre-pie "bad split branch" s branch)])]))
                (like s (list op (go p) (like motive (append ids (list (go (last mm) env)))) b))]
               [(list (or 'Record 'make-record 'make-record/named 'get 'split-record 'with-record) name args ...)
                (define schema (or (and (identifier? name) (global-ref name records))
                                   (raise-syntax-error 'pre-pie "unknown record" s name)))
                ;; Schema stores a scoped expansion in the definition context.
                (define labels (schema-labels schema))
                (define shape (schema-shape schema))
                (define len (length labels))
                (match (cons head args)
                  [(list 'Record) shape]
                  [(cons 'make-record/named vals)
                   (define names+values
                     (for/list ([v vals])
                       (match (syntax->list v)
                         [(list (? identifier? name) value) (cons (syntax-e name) value)]
                         [_ (raise-syntax-error 'pre-pie "expected [field value]" s v)])))
                   (unless (and (= len (length names+values))
                                (not (check-duplicates (map car names+values)))
                                (andmap (lambda (label) (assq label names+values)) labels))
                     (raise-syntax-error 'pre-pie "missing, unknown, or duplicate named field" s))
                   ;; Field dependencies and emitted order always follow the
                   ;; declaration, not the order of the labels at this call.
                   (define ordered (map (lambda (label) (cdr (assq label names+values))) labels))
                   (go (like s (list* 'make-record name ordered)))]
                  [(cons 'make-record vals)
                   (unless (= len (length vals)) (raise-syntax-error 'pre-pie "constructor arity" s))
                   (define tail (like s (syntax-e (global-ref #'null-value globals))))
                   (like s (list 'ann (foldr (lambda (v acc) (like s (list 'pack v acc)))
                                             tail (map go vals)) shape))]
                  [(list 'get value label)
                   (define i (index-of labels (syntax-e label)))
                   (unless i (raise-syntax-error 'pre-pie "unknown field" s label))
                   (define p0 (like s (list 'ann (go value) shape)))
                   (define ps (for/fold ([p p0]) ([_ (in-range i)]) (like s (list 'cdr p))))
                   (like s (list 'car ps))]
                  ;; All fields, including the last, are Sigma heads.
                  ;; The old two-field split-record has a different tail
                  ;; representation: fail explicitly rather than silently
                  ;; accepting a wrong pattern.
                  [(list 'split-record _ ...)
                   (raise-syntax-error 'pre-pie "legacy split-record unavailable for Null-terminated records; use with-record" s)]
                  [(list 'with-record value named body)
                   (raise-syntax-error 'pre-pie "with-record needs an ordinary : Result annotation here (expected result not syntactically available)" s)]
                  [(list 'with-record value named colon result body)
                   #:when (eq? (syntax-e colon) ':)
                   (define pairs (or (syntax->list named) '()))
                   (define labels+vars
                     (for/list ([p pairs])
                       (match (syntax->list p)
                         [(list (? identifier? label) (? identifier? var))
                          (cons (syntax-e label) var)]
                         [_ (raise-syntax-error 'pre-pie "expected [field binder]" s p)])))
                   (unless (and (= len (length labels+vars))
                                (not (check-duplicates (map car labels+vars)))
                                (andmap (lambda (label) (assq label labels+vars)) labels))
                     (raise-syntax-error 'pre-pie "missing, unknown, or duplicate pattern field" s named))
                   (define xs (map (lambda (label) (cdr (assq label labels+vars))) labels))
                   (emit-pattern shape (outer-expand value (sub1 fuel)) xs colon result body)]
                  [_ (raise-syntax-error 'pre-pie "malformed record operation" s)])]
               [(list 'match value clause)
                (raise-syntax-error 'pre-pie "match needs an ordinary : Result here (expected result not syntactically available)" s)]
               [(list 'match value marker result clause)
                #:when (eq? (syntax-e marker) ':)
                (compile-match value marker result clause)]
               [(list 'match _ marker _ _)
                #:when (eq? (syntax-e marker) '#:motive)
                (raise-syntax-error 'pre-pie "match no longer accepts #:motive; use : Result or explicit split" s)]
               [(list 'match _ ...)
                (raise-syntax-error 'pre-pie "only one irrefutable record/List pattern clause supported" s)]
               [(list (? (lambda (n) (memq n (append specials '(Record make-record make-record/named get split-record with-record match))))))
                (raise-syntax-error 'pre-pie "malformed mathematical form" s)]
               [(list '= A x y) (like s (list 'Id (go A) (go x) (go y)))]
               [(list 'ann e t)
                ;; Only the same bounded visible-result adapter already
                ;; used for declared bodies; never guess a general motive.
                (define core (go t))
                (like s (list 'ann (compile-expected e t core locals globals records (sub1 fuel)) core))]
               [(list* (? (lambda (n) (memq n '(Pair pack Id -> → ann)))) args)
                (like s (cons op (map go args)))]
               [(list* (? (lambda (n) (memq n specials))) _)
                (raise-syntax-error 'pre-pie "malformed mathematical form" s)]
               [_ (if (null? rest) (go op)
                      (like s (map go (cons op rest))))])])]
         [_ (raise-syntax-error 'pre-pie "expected a mathematical expression" s)])])))

(define-syntax (checked-body stx)
  (syntax-case stx ()
    [(_ (import ...) form ...)
     (let ()
       (define given (syntax->list #'(import ...)))
       (define imports
         (foldr (lambda (id imports)
                 (if (ormap (lambda (x) (free-identifier=? x id)) imports)
                     imports (cons id imports)))
                given (list #'refl #'null-type #'null-value #'pie-pair #'pie-first #'pie-second #'pie-cons #'pie-car #'pie-cdr)))
       (define-values (import-keys _) (bind imports '() stx))
       (define globals (map cons imports import-keys))
       (define records '())
       (define out '())
       (define keys '())
       (let loop ([fs (syntax->list #'(form ...))])
         (unless (null? fs)
           (define f (car fs))
           (syntax-case f ()
             [(record _ ...)
              (eq? (syntax-e #'record) 'record)
              (let ()
                (define-values (ctor name fields accessors) (record-info f))
                (define introduced (list* ctor name accessors))
                (when (or (check-duplicates introduced free-identifier=?)
                          (ormap (lambda (x) (namespace-ref x globals records)) introduced))
                  (raise-syntax-error 'pre-pie "duplicate mathematical/type binding" f))
                ;; All names are checked by the same binder validator.
                (define-values (_validated _) (bind introduced '() f))
                (define-values (ids env) (bind (map car fields) '() f))
                (define renamed (map cons (map car fields) ids))
                (define tys
                  (for/list ([fi fields] [i (in-naturals)])
                    (compile-term (cadr fi) (take renamed i) globals records)))
                (define all-fields (map (lambda (id ty) (list id ': ty)) ids tys))
                (define tail (like f (syntax-e (global-ref #'null-type globals))))
                (define null-term (like f (syntax-e (global-ref #'null-value globals))))
                (define shape (if (null? all-fields) tail (like f (list 'Sigma all-fields tail))))
                (define r (schema name ctor (map syntax-e (map car fields)) shape ids tys))
                ;; Constructor and field selectors are ordinary transparent,
                ;; checked functions. Large shapes need not inhabit U.
                (define (emit name ty body)
                  (define key (fresh name))
                  (set! out (list* (like f (list 'define key body))
                                   (like f (list ': key ty)) out))
                  (set! globals (cons (cons name key) globals))
                  (set! keys (cons key keys)))
                (define ctor-type (if (null? ids) shape (like f (list 'Pi all-fields shape))))
                (define ctor-body (foldr (lambda (x v) (like f (list 'pack x v))) null-term ids))
                (emit ctor ctor-type (if (null? ids) ctor-body (like f (list 'lambda ids ctor-body))))
                (for ([accessor accessors] [ty tys] [i (in-naturals)])
                  (define p (fresh accessor))
                  (define replacements
                    (for/list ([id (take ids i)] [j (in-naturals)])
                      (cons id (projection f p j))))
                  (define codomain (replace-identities ty replacements))
                  (emit accessor (like f (list 'Pi (list (list p ': shape)) codomain))
                        (like f (list 'lambda (list p) (projection f p i)))))
                (set! records (cons (cons name r) records))
                (loop (cdr fs)))]
             [(md pat value)
              (eq? (syntax-e #'md) 'match-define)
              (let ()
                (define-values (ctor xs)
                  (match (syntax->list #'pat)
                    [(cons (? identifier? ctor) xs)
                     (unless (andmap identifier? xs)
                       (raise-syntax-error 'pre-pie "only irrefutable identifier field patterns supported" f #'pat))
                     (values ctor xs)]
                    [_ (raise-syntax-error 'pre-pie "expected record or List pattern" f #'pat)]))
                (define bound-xs (filter (lambda (x) (not (wildcard? x))) xs))
                (when (or (check-duplicates bound-xs free-identifier=?)
                          (ormap (lambda (x) (namespace-ref x globals records)) bound-xs))
                  (raise-syntax-error 'pre-pie "duplicate mathematical/type binding" f #'pat))
                (define-values (_validate _) (bind bound-xs '() f))
                (define r (schema-by-ctor ctor records))
                (define-values (shape plain ids tys)
                  (cond
                    [r
                     (unless (= (length xs) (length (schema-labels r)))
                       (raise-syntax-error 'pre-pie "record pattern arity" f #'pat))
                     (values (schema-shape r) #'value (schema-ids r) (schema-types r))]
                    [(list-pattern? #'pat)
                     (define vv (syntax->list #'value))
                     (define-values (plain ty)
                       (cond [(and vv (= (length vv) 3) (eq? (syntax-e (car vv)) 'ann))
                              (values (cadr vv) (caddr vv))]
                             [(null? xs) (values #'value (like f (list #'pie-List)))]
                             [else (raise-syntax-error 'pre-pie "top-level List match-define needs (ann value (List ...))" f #'value)]))
                     (match (syntax->list ty)
                       [#f #:when (and (null? xs) (identifier? ty)
                                       (free-identifier=? ty #'null-type))
                        (values (compile-term ty '() globals records) plain '() '())]
                       [(cons (? identifier? list-op) ts)
                        #:when (free-identifier=? list-op #'pie-List)
                        (unless (= (length xs) (length ts))
                          (raise-syntax-error 'pre-pie "List pattern arity" f #'pat))
                        (values (compile-term ty '() globals records) plain
                                (map fresh xs)
                                (map (lambda (t) (compile-term t '() globals records)) ts))]
                       [_ (raise-syntax-error 'pre-pie "List pattern requires visible List shape" f ty)])]
                    [else (raise-syntax-error 'pre-pie "unknown record/List constructor pattern" f ctor)]))
                ;; The hidden scrutinee is a single ordinary checked global.
                ;; It is not returned as a host export. Field bindings are
                ;; transparent projections, preserving opaque input terms.
                (define key (fresh (like f 'matched)))
                (define e (compile-term plain '() globals records))
                (set! out (list* (like f (list 'define key e))
                                 (like f (list ': key shape)) out))
                (for ([x xs] [ty tys] [i (in-naturals)] #:unless (wildcard? x))
                  (define replacements
                    (for/list ([id (take ids i)] [j (in-naturals)])
                      (cons id (projection f key j))))
                  (define field-ty (replace-identities ty replacements))
                  (define field-key (fresh x))
                  (set! out (list* (like f (list 'define field-key (projection f key i)))
                                   (like f (list ': field-key field-ty)) out))
                  (set! globals (cons (cons x field-key) globals))
                  (set! keys (cons field-key keys)))
                (loop (cdr fs)))]
             [(colon decl ty)
              (and (eq? (syntax-e #'colon) ':) (identifier? #'decl) (pair? (cdr fs)))
              (let ()
                (define def (cadr fs))
                (define pp (syntax->list def))
                (unless (and pp (= (length pp) 3) (memq (syntax-e (car pp)) '(define define-opaque)))
                  (raise-syntax-error 'pre-pie "annotation must be followed by its definition" f))
                (define-values (name body)
                  (if (identifier? (cadr pp))
                      (values (cadr pp) (caddr pp))
                      (match (syntax->list (cadr pp))
                        [(cons (? identifier? x) args)
                         (values x (like def (list 'lambda args (caddr pp))))]
                        [_ (raise-syntax-error 'pre-pie "bad definition header" def)])))
                (unless (bound-identifier=? name #'decl)
                  (raise-syntax-error 'pre-pie "definition name does not match annotation" def))
                (when (namespace-ref name globals records) (raise-syntax-error 'pre-pie "duplicate mathematical/type binding" f name))
                (define-values (nn ignored) (bind (list name) '() f))
                (define key (car nn))
                (define ty* (compile-term #'ty '() globals records))
                (define e* (compile-expected body #'ty ty* '() globals records))
                (set! out (list* (like def (list (car pp) key e*)) (like f (list ': key ty*)) out))
                (set! globals (cons (cons name key) globals))
                (set! keys (cons key keys))
                (loop (cddr fs)))]
             [_ (raise-syntax-error 'pre-pie "expected record or annotated definition" f)])))
       ;; Avoid adding an unused new library dependency to old exact
       ;; declaration closures. An explicit import always remains present.
       (define (mentioned? key)
         (define (walk t)
           (cond [(identifier? t) (eq? (syntax-e t) (syntax-e key))]
                 [(syntax->list t) => (lambda (xs) (ormap walk xs))]
                 [else #f]))
         (ormap walk out))
       (define chosen
         (for/list ([id imports] [key import-keys]
                    #:when (or (not (ormap (lambda (x) (free-identifier=? id x))
                                           (list #'pie-pair #'pie-first #'pie-second #'pie-cons #'pie-car #'pie-cdr)))
                               (ormap (lambda (x) (free-identifier=? x id)) given)
                               (mentioned? key)))
           (cons id key)))
       (with-syntax ([(checked-import ...) (map car chosen)]
                     [(key ...) (reverse keys)]
                     [(import-key ...) (map cdr chosen)]
                     [(normal ...) (reverse out)])
         #'(initialize (list checked-import ...) '(import-key ...) '(key ...)
                      (list (quote-syntax normal) ...))))]))

(define-syntax (pie-module-begin stx)
  (syntax-case stx ()
    [(_ body ...)
     (let ()
       (define imports '())
       (define host '())
       (define terms '())
       (for* ([raw (syntax->list #'(body ...))]
              [f (lower-top raw
                    ;; An existing adjacent type declaration must still
                    ;; check its own type AND an RHS ascription. Do not
                    ;; manufacture a second declaration or discard either.
                    (and (pair? terms)
                         (match (syntax->list (car terms))
                           [(list op _ _) (eq? (syntax-e op) ':)]
                           [_ #f])))])
         (match (syntax->list f)
           [(cons op items)
            (case (syntax-e op)
              [(imports) (set! imports (append imports items))]
              [(require provide define-syntax-rule) (set! host (cons f host))]
              [else (set! terms (cons f terms))])]
           [_ (raise-syntax-error 'pre-pie "invalid module form" f)]))
       ;; Create actual module bindings before expanding checked-body.  The
       ;; resolver must see Racket's origin identity, not unbound spelling.
       (define exported
         (append-map
          (lambda (t)
            (match (syntax->list t)
              [(list op _ ...) #:when (eq? (syntax-e op) 'record)
               (define-values (ctor _name _fields accessors) (record-info t))
               (cons ctor accessors)]
              [(list op pat _) #:when (eq? (syntax-e op) 'match-define)
               (match (syntax->list pat)
                 [(cons _ xs) (unless (andmap identifier? xs)
                                (raise-syntax-error 'pre-pie "bad pattern binder" t pat))
                              (filter (lambda (x) (not (wildcard? x))) xs)]
                 [_ (raise-syntax-error 'pre-pie "bad pattern" t pat)])]
              [(list op name _) #:when (eq? (syntax-e op) ':) (list name)]
              [_ '()]))
          (reverse terms)))
       (define duplicate (check-duplicates exported free-identifier=?))
       (when duplicate
         (raise-syntax-error 'pre-pie "duplicate mathematical binding" stx duplicate))
       (with-syntax ([(host ...) (reverse host)] [(import ...) imports]
                     [(form ...) (reverse terms)] [(term-id ...) exported]
                     [(index ...) (range (length exported))])
         #'(#%module-begin host ...
             (define checked-bundle (checked-body (import ...) form ...))
             (define-values (term-id) (list-ref checked-bundle index)) ...)))]))
