#lang racket/base
(require racket/list racket/string
         (only-in racket/base [let host-racket-let] [let* host-racket-let*]
                  [set! host-racket-set!])
         (only-in "../elaborator.rkt" check-source verify-source
                  exn:fail:pre-pie? exn:fail:pre-pie-source)
         (only-in "check.rkt" exn:fail:pre-pie)
         (for-syntax racket/base racket/list racket/match syntax/apply-transformer))
(provide (rename-out [pie-module-begin #%module-begin])
         require provide rename-in rename-out prefix-in only-in except-in all-from-out submod file for-syntax
         define-syntax define-syntax-rule refl
         (rename-out
                     [kw-type0 Type0]
                     [kw-word Word]
                     [kw-pi Pi] [kw-pi Π]
                     [kw-sigma Sigma] [kw-sigma Σ]
                     [kw-lambda lambda] [kw-lambda λ]
                     [kw-j J]
                     [kw-split split]
                     [kw-pair Pair]
                     [kw-pack pack]
                     [kw-id Id]
                     [kw-eq =]
                     [kw-arrow ->] [kw-arrow →]
                     [kw-ann ann]
                     [kw-record-op Record]
                     [kw-make-record make-record]
                     [kw-make-record-named make-record/named]
                     [kw-get get]
                     [kw-split-record split-record]
                     [kw-with-record with-record]
                     [kw-match match]
                     [kw-match-define match-define]
                     [kw-let let] [kw-let* let*] [kw-set! set!]
                     [kw-record record]
                     [kw-define define]
                     [kw-opaque define-opaque]
                     [kw-colon :])
         (rename-out [null-type Null] [null-value null]
                     [pie-List List] [pie-List* List*] [pie-list list] [pie-list* list*]
                     [pie-pair cons*] [pie-first car*] [pie-second cdr*]
                     [pie-cons cons] [pie-car car] [pie-cdr cdr] [pie-Pairof Pairof]))

;; A binding is a checked graph node and its private canonical stock name.
;; Only native mathematical bindings can enter the resolver. The public
;; lexical universe token Type0 lowers to the unchanged stock atom U.
;;
;; Present the stock checker's universe diagnostics in the public language.
;; This is only presentation: preserve the source syntax and exception
;; type/continuation marks, never replace a user binder or alter raw .pp
;; output. Resolved mathematical names are fresh symbols, distinct from U.
(define (surface-datum d)
  (cond [(eq? d 'U) 'Type0]
        [(pair? d) (cons (surface-datum (car d)) (surface-datum (cdr d)))]
        [else d]))
(define (surface-source-error e)
  (define msg (exn-message e))
  (define src (exn:fail:pre-pie-source e))
  (define shown
    (cond [(string-suffix? msg "U is a large type, not an inhabitant of U")
           (regexp-replace #rx"U is a large type, not an inhabitant of U$" msg
                           "Type0 is a large type, not an inhabitant of Type0")]
          [(string-suffix? msg "large type is not an inhabitant of U")
           (regexp-replace #rx"large type is not an inhabitant of U$" msg
                           "large type is not an inhabitant of Type0")]
          [else
           (define datum (syntax->datum src))
           (define raw (format "~s" datum))
           (define replacement (format "~s" (surface-datum datum)))
           (define prefix
             (for/or ([heading '("type mismatch: " "not a type: ")])
               (define suffix (string-append heading raw))
               (and (string-suffix? msg suffix) heading)))
           (if prefix
               (string-append (substring msg 0 (- (string-length msg) (string-length raw)))
                              replacement)
               msg)]))
  (if (equal? shown msg) (raise e)
      (raise (exn:fail:pre-pie shown (exn-continuation-marks e) src))))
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
  (define source
    (with-handlers ([exn:fail:pre-pie? surface-source-error])
      (check-source all #:budget 100000000 #:surface-locals? #t)))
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
(begin-for-syntax
  (struct math-binding (rt-id)
    #:property prop:procedure
    (lambda (self stx)
      (raise-syntax-error 'pre-pie "mathematical binding is not a host expression" stx)))
  (struct record-constructor math-binding (schema-id))
  (struct exported-schema (payload)
    #:property prop:procedure (lambda (self stx)
      (raise-syntax-error 'pre-pie "record schema is not a host expression" stx)))
  ;; Mathematical transformers carry checked declarations or compiled
  ;; structural schemas. They are not ordinary host macro transformers.
  (define (host-transformer? v)
    (and (procedure? v) (not (math-binding? v)) (not (exported-schema? v))))
  (define (binding-value id)
    (and (identifier? id) (syntax-local-value id (lambda () #f))))
  (define (math-slot id)
    (define obj (binding-value id))
    (and (math-binding? obj) (math-binding-rt-id obj)))
  (struct math-syntax (tag)
    #:property prop:procedure
    (lambda (self stx)
      (raise-syntax-error 'pre-pie "mathematical syntax is not a host expression" stx)))
  ;; Intrinsic surface syntax is identified by its native lexical binding,
  ;; not by its external spelling. Neither marker is a proof certificate.
  (define native-keywords
    (list (cons #'kw-type0 'U)
               (cons #'kw-word 'Word)
               (cons #'kw-pi 'Pi)
               (cons #'kw-sigma 'Sigma)
               (cons #'kw-lambda 'lambda)
               (cons #'kw-j 'J)
               (cons #'kw-split 'split)
               (cons #'kw-pair 'Pair)
               (cons #'kw-pack 'pack)
               (cons #'kw-id 'Id)
               (cons #'kw-eq '=)
               (cons #'kw-arrow '->)
               (cons #'kw-ann 'ann)
               (cons #'kw-record-op 'Record)
               (cons #'kw-make-record 'make-record)
               (cons #'kw-make-record-named 'make-record/named)
               (cons #'kw-get 'get)
               (cons #'kw-split-record 'split-record)
               (cons #'kw-with-record 'with-record)
               (cons #'kw-match 'match)
               (cons #'kw-match-define 'match-define)
               (cons #'kw-let 'let) (cons #'kw-let* 'let*)
               (cons #'kw-set! 'set!)
               (cons #'kw-local-sequence 'local-sequence)
               (cons #'kw-record 'record)
               (cons #'kw-define 'define)
               (cons #'kw-opaque 'define-opaque)
               (cons #'kw-colon ':)))
  (define (keyword id)
    (and (identifier? id)
         (for/or ([p native-keywords])
           (and (free-identifier=? id (car p)) (cdr p)))))
  (define (native-directive? id)
    (and (identifier? id)
         (ormap (lambda (h) (free-identifier=? id h))
                (list #'require #'provide #'define-syntax #'define-syntax-rule)))))
(define-syntax kw-type0 (math-syntax 'U))
(define-syntax kw-word (math-syntax 'Word))
(define-syntax kw-pi (math-syntax 'Pi))
(define-syntax kw-sigma (math-syntax 'Sigma))
(define-syntax kw-lambda (math-syntax 'lambda))
(define-syntax kw-j (math-syntax 'J))
(define-syntax kw-split (math-syntax 'split))
(define-syntax kw-pair (math-syntax 'Pair))
(define-syntax kw-pack (math-syntax 'pack))
(define-syntax kw-id (math-syntax 'Id))
(define-syntax kw-eq (math-syntax '=))
(define-syntax kw-arrow (math-syntax '->))
(define-syntax kw-ann (math-syntax 'ann))
(define-syntax kw-record-op (math-syntax 'Record))
(define-syntax kw-make-record (math-syntax 'make-record))
(define-syntax kw-make-record-named (math-syntax 'make-record/named))
(define-syntax kw-get (math-syntax 'get))
(define-syntax kw-split-record (math-syntax 'split-record))
(define-syntax kw-with-record (math-syntax 'with-record))
(define-syntax kw-match (math-syntax 'match))
(define-syntax kw-match-define (math-syntax 'match-define))
(define-syntax kw-let (math-syntax 'let))
(define-syntax kw-let* (math-syntax 'let*))
(define-syntax kw-set! (math-syntax 'set!))
;; Private surface bridge: actual syntax children carry unavailable
;; lexical identities through native macro scopes. Never a public keyword.
(define-syntax kw-local-sequence (math-syntax 'local-sequence))
(define-syntax kw-record (math-syntax 'record))
(define-syntax kw-define (math-syntax 'define))
(define-syntax kw-opaque (math-syntax 'define-opaque))
(define-syntax kw-colon (math-syntax ':))
(define-syntax refl (math-binding #'rt-refl))
(define-syntax null-type (math-binding #'rt-null-type))
(define-syntax null-value (math-binding #'rt-null-value))
(define-syntax pie-pair (math-binding #'rt-pair))
(define-syntax pie-first (math-binding #'rt-first))
(define-syntax pie-second (math-binding #'rt-second))
(define-syntax pie-cons (math-binding #'rt-cons))
(define-syntax pie-car (math-binding #'rt-car))
(define-syntax pie-cdr (math-binding #'rt-cdr))
(define refl-key (gensym 'refl))
(define rt-refl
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
(define rt-null-type (car null-terms))
(define rt-null-value (cadr null-terms))
;; Native hygienic macros: no new kernel syntax for variable arity.
;; Checked ordinary small-family constructor; its body uses existing pack.
(define pair-key (gensym 'cons*))
(define rt-pair
  (car (initialize '() '() (list pair-key)
                   (list (datum->syntax #f
                           `(: ,pair-key (Pi ([A : U] [a : A] [F : (-> A U)] [b : (F a)])
                                           (Sigma ([x : A]) (F x)))))
                         (datum->syntax #f `(define ,pair-key (lambda (A a F b) (pack a b))))))))
;; Small-family operations. All are transparent checked term descriptors.
(define first-key (gensym 'car*))
(define rt-first
  (car (initialize '() '() (list first-key)
         (list (datum->syntax #f
                 `(: ,first-key (Pi ([A : U] [F : (-> A U)] [p : (Sigma ([x : A]) (F x))]) A)))
               (datum->syntax #f
                 `(define ,first-key (lambda (A F p) (split p (z A) ((x y) x)))))))))
(define second-key (gensym 'cdr*))
(define rt-second
  (car (initialize (list rt-first) (list first-key) (list second-key)
         (list (datum->syntax #f
                 `(: ,second-key (Pi ([A : U] [F : (-> A U)] [p : (Sigma ([x : A]) (F x))])
                                     (F (,first-key A F p)))))
               (datum->syntax #f
                 `(define ,second-key (lambda (A F p)
                     (split p (z (F (,first-key A F z))) ((x y) y)))))))))
(define cons-key (gensym 'cons))
(define rt-cons
  (car (initialize (list rt-pair) (list pair-key) (list cons-key)
         (list (datum->syntax #f
                 `(: ,cons-key (Pi ([A : U] [a : A] [B : U] [b : B]) (Pair A B))))
               (datum->syntax #f
                 `(define ,cons-key (lambda (A a B b) (,pair-key A a (lambda (z) B) b))))))))
(define car-key (gensym 'car))
(define rt-car
  (car (initialize (list rt-first) (list first-key) (list car-key)
         (list (datum->syntax #f
                 `(: ,car-key (Pi ([A : U] [B : U] [p : (Pair A B)]) A)))
               (datum->syntax #f
                 `(define ,car-key (lambda (A B p) (,first-key A (lambda (z) B) p))))))))
(define cdr-key (gensym 'cdr))
(define rt-cdr
  (car (initialize (list rt-second) (list second-key) (list cdr-key)
         (list (datum->syntax #f
                 `(: ,cdr-key (Pi ([A : U] [B : U] [p : (Pair A B)]) B)))
               (datum->syntax #f
                 `(define ,cdr-key (lambda (A B p) (,second-key A (lambda (z) B) p))))))))
(define-syntax (pie-List* stx)
  (syntax-case stx ()
    [(_) (raise-syntax-error 'List* "expected at least the tail type" stx)]
    [(_ A) #'A]
    [(_ A B Bs ...) (syntax/loc stx (kw-pair A (pie-List* B Bs ...)))]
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
(define-syntax-rule (pie-Pairof A B) (kw-pair A B))

(begin-for-syntax
  (define (list-mode op)
    (cond [(free-identifier=? op #'pie-list) 'fixed]
          [(free-identifier=? op #'pie-list*) 'explicit]
          [else #f]))
  (define atoms '(U Word))
  (define specials '(Pi Sigma lambda J split Pair pack Id = -> ann let let*))
  (define (like s d) (datum->syntax s d s s))
  (define (fresh s) (like s (gensym (syntax-e s))))
  (define (local-ref x env)
    (for/or ([p env]) (and (bound-identifier=? x (car p)) (cdr p))))
  (define (global-ref x env)
    (for/or ([p env]) (and (free-identifier=? x (car p)) (cdr p))))
  (define discover (make-parameter (lambda (x) #f)))
  (define (term-ref x env) (or (global-ref x env) ((discover) x)))
  (define (bind ids env at)
    (unless (and (andmap identifier? ids)
                 (not (check-duplicates ids bound-identifier=?))
                 (not (ormap (lambda (x) (or (eq? (keyword x) ':) (memq (syntax-e x) '(_ #%refl #%local-definitions imports)))) ids)))
      (raise-syntax-error 'pre-pie "invalid or duplicate mathematical binders" at))
    (define fresh-ids (map fresh ids))
    (values fresh-ids (append (map cons ids fresh-ids) env)))
  ;; Curried abstraction/local binding is a sequence of unary binders.
  ;; The same spelling may occur again; each slot is fresh and the latest
  ;; lexical identity wins. Pattern/record/motive groups still use bind.
  (define (extend-abstract x id env)
    (if (wildcard? x) env (cons (cons x id) env)))
  (define (abstract-bind ids env at)
    (define-values (rev inner)
      (for/fold ([rev '()] [scope env]) ([x ids])
        (define actual (if (wildcard? x) (fresh x) x))
        (define-values (one _) (bind (list actual) '() at))
        (define id (car one))
        (values (cons id rev) (extend-abstract x id scope))))
    (values (reverse rev) inner))
  (define (groups s at [core? #f])
    (define fs (syntax->list s))
    (unless fs (raise-syntax-error 'pre-pie "expected a proper telescope" at s))
    (for/list ([f fs])
      (syntax-case f ()
        [(name colon type)
         (and (identifier? #'name) (if core? (eq? (syntax-e #'colon) ':) (eq? (keyword #'colon) ':)))
         (list #'name #'type)]
        [_ (raise-syntax-error 'pre-pie "expected [name : type]" at f)])))
  (struct schema (type-name ctor labels shape ids types) #:transparent)
  (define (record-info f)
    (match (syntax->list f)
      [(list head ctor gs flag name)
       #:when (and (eq? (keyword head) 'record)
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
  (define discover-schema (make-parameter (lambda (id) #f)))
  (define (schema-by-name id records)
    (or (global-ref id records) ((discover-schema) id)))
  (define (schema-by-ctor id records)
    (or (for/or ([p records]) (and (free-identifier=? id (schema-ctor (cdr p))) (cdr p)))
        (let ([binding (binding-value id)])
          (and (record-constructor? binding)
               ((discover-schema) (record-constructor-schema-id binding))))))
  (define (namespace-ref x globals records)
    (or (eq? (syntax-e x) '_) (global-ref x globals) (global-ref x records)))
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
  ;; Body definitions are explicitly sequential, nonrecursive. Keep the
  ;; historical match-define -> match path and insert each ordinary
  ;; definition as one transparent let*. A leading signature is adjacent.
  ;; Each independent body block tracks ordinary local definitions only.
  ;; Pattern definitions retain their historical abstract split scopes.
  (define current-unavailable-locals (make-parameter '()))
  (define macro-source-origin (gensym 'macro-source-origin))
  (define (sequence-body forms at [shadowed '()])
    (define-values (body ignored) (sequence-body/internal forms at shadowed '() '()))
    body)
  ;; Return both lowered body and future binding identities. Processing in
  ;; source order is essential: expand each leading macro only once, with
  ;; shadowing from earlier definitions, before recording its actual names.
  (define (sequence-body/internal forms at shadowed seen owned)
    ;; seen records declarations for the duplicate-definition gate.
    ;; owned records still-visible ordinary definitions in this body only.
    ;; A pattern may hide a capability, but never erases declaration history.
    (define (owned-after-pattern pat)
      (match (syntax->list pat)
        [(cons _ xs)
         (filter (lambda (x) (not (mentions-any? x (filter identifier? xs)))) owned)]
        [_ owned]))
    (define (extend pat)
      (match (syntax->list pat)
        [(cons _ xs) (append (filter (lambda (x) (and (identifier? x) (not (wildcard? x)))) xs)
                             shadowed)]
        [_ shadowed]))
    (define (actual? op tag)
      (and (eq? (keyword op) tag) (not (mentions-any? op shadowed))))
    (define (rest-binding name rhs rest [ty #f] #:version? [version? #f])
      (when (and (not version?) (not (wildcard? name)) (mentions-any? name seen))
        (raise-syntax-error 'pre-pie "duplicate local definition in the same body block" name))
      (define declaration? (and (not version?) (not (wildcard? name))))
      (define seen* (if declaration? (cons name seen) seen))
      (define owned* (if declaration? (cons name owned) owned))
      (define b (if ty (list name #'kw-colon ty rhs) (list name rhs)))
      (define-values (tail later)
        (sequence-body/internal rest at (cons name shadowed) seen* owned*))
      (define pending (if declaration? (cons name later) later))
      (values (like at (list #'kw-local-sequence pending (list b) tail))
              pending))
    (define (definition f rest [signature #f] [signed-name #f])
      (match (syntax->list f)
        [(list op header colon ty bodies ...)
         #:when (and (actual? op 'define) (eq? (keyword colon) ':) (not signature))
         (cond [(identifier? header)
                (unless (= (length bodies) 1)
                  (raise-syntax-error 'pre-pie "annotated local variable definition needs one expression" f))
                (rest-binding header (car bodies) rest ty)]
               [else
                (define-values (name gs) (typed-head header f))
                (rest-binding name (typed-abstraction-ascription f gs ty bodies shadowed) rest)])]
        [(list op header bodies ...)
         #:when (actual? op 'define)
         (define-values (name rhs)
           (cond [(identifier? header)
                  (unless (= (length bodies) 1)
                    (raise-syntax-error 'pre-pie "local variable definition needs one expression" f))
                  (values header (car bodies))]
                 [else
                  (match (syntax->list header)
                    [(cons (? identifier? name) args)
                     (unless (and signature (andmap identifier? args))
                       (raise-syntax-error 'pre-pie "local function head needs typed parameters and result or a prior signature" f header))
                     (values name (like f (list #'kw-lambda args (sequence-body bodies f (append args shadowed)))))]
                    [_ (raise-syntax-error 'pre-pie "bad local function header" f header)])]))
         (when (and signed-name (not (bound-identifier=? name signed-name)))
           (raise-syntax-error 'pre-pie "local definition name does not match signature" f))
         (rest-binding name rhs rest signature)]
        [_ (raise-syntax-error 'pre-pie "local signature must be followed by its definition" f)]))
    ;; Native macros may reveal a leading definition; expand only the
    ;; leading form, at most once per transformer step. Final expressions
    ;; continue through the ordinary term/expected compiler instead.
    (define (expand-leading f fuel)
      (when (zero? fuel) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" f))
      (match (syntax->list f)
        [(cons (? identifier? op) _)
         (when (and (free-identifier=? op #'host-racket-set!)
                    (not (mentions-any? op shadowed)))
           (raise-syntax-error 'pre-pie "Racket set! is not mathematical syntax; import Pre-Pie set! for macro templates" f))
         (define tr (and (not (mentions-any? op shadowed)) (not (keyword op))
                         (not (list-mode op)) (binding-value op)))
         (if (host-transformer? tr)
             (expand-leading (syntax-local-apply-transformer tr op 'expression #f f) (sub1 fuel))
             f)]
        [_ f]))
    (when (and (pair? forms) (pair? (cdr forms)))
      (set! forms (cons (expand-leading (car forms) 10000) (cdr forms))))
    (cond [(null? forms) (raise-syntax-error 'pre-pie "definition has no body" at)]
          [(null? (cdr forms))
           (define f (car forms))
           (when (and (pair? (syntax-e f))
                      (let ([xs (syntax->list f)])
                        (and xs (pair? xs) (memq (keyword (car xs)) '(define : match-define set!))
                             (not (mentions-any? (car xs) shadowed)))))
             (raise-syntax-error 'pre-pie (if (eq? (keyword (car (syntax->list f))) 'set!)
                                             "set! needs a final result"
                                             "local definitions need a final result") at f))
           (values f '())]
          [else
           (match (syntax->list (car forms))
             [(list op pat value)
              #:when (actual? op 'match-define)
              (define-values (tail later)
                (sequence-body/internal (cdr forms) at (extend pat) seen (owned-after-pattern pat)))
              (values (like at (list #'kw-match value (list pat tail)))
                      later)]
             [(list op pat value colon result)
              #:when (and (actual? op 'match-define) (eq? (keyword colon) ':))
              (define-values (tail later)
                (sequence-body/internal (cdr forms) at (extend pat) seen (owned-after-pattern pat)))
              (values (like at (list #'kw-match value #'kw-colon result (list pat tail)))
                      later)]
             [(list op (? identifier? name) type)
              #:when (actual? op ':)
              (when (wildcard? name)
                (raise-syntax-error 'pre-pie "anonymous local binding cannot have an independent signature" name))
              (unless (pair? (cddr forms))
                (raise-syntax-error 'pre-pie "local signature/definition need a final result" at (car forms)))
              (definition (expand-leading (cadr forms) 10000) (cddr forms) type name)]
             [(list op _ ...)
              #:when (actual? op 'define)
              (definition (car forms) (cdr forms))]
             [(list op (? identifier? name) rhs)
              #:when (actual? op 'set!)
              (unless (and (not (wildcard? name)) (mentions-any? name owned))
                (raise-syntax-error 'pre-pie "set! target must be a named local definition earlier in this body" (car forms) name))
              ;; The same transparent binding compiler allocates a fresh
              ;; canonical version. RHS sees the old local environment.
              (rest-binding name rhs (cdr forms) #:version? #t)]
             [(list op _ ...)
              #:when (actual? op 'set!)
              (raise-syntax-error 'pre-pie "expected (set! name rhs); use (ann rhs type) for ascription" (car forms))]
             [_ (raise-syntax-error 'pre-pie "only leading match-define forms, local define/signature forms, set! forms and one result are supported" at (car forms))])]))
  ;; Every explicitly typed lambda becomes the ordinary source ascription
  ;; of an untyped lambda. Its telescope is shared *as syntax*: during
  ;; compilation the Pi and lambda binders acquire independent fresh
  ;; identities, with the same lexical origins and the same scopes.
  (define (typed-abstraction-ascription where gs result bodies [shadowed '()])
    ;; Preserve each separate group and its lexical scopes. Flattening
    ;; nested heads would reject a legitimate shadow or change which
    ;; earlier binder a domain refers to.
    (define-values (untyped type)
      (for/fold ([e (sequence-body bodies where (append (append-map (lambda (g) (map car (groups g where))) gs) shadowed))] [t result])
                ([g (in-list (reverse gs))])
        (define fields (groups g where))
        (values (like where (list #'kw-lambda (map car fields) e))
                (like where (list #'kw-pi g t)))))
    (like where (list #'kw-ann untyped type)))
  (define (typed-lambda-ascription expr [shadowed '()])
    (match (syntax->list expr)
      [(list op gs colon result bodies ...)
       #:when (and (eq? (keyword op) 'lambda)
                   (eq? (keyword colon) ':))
       (typed-abstraction-ascription expr (list gs) result bodies shadowed)]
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
      [(list op e t) #:when (eq? (keyword op) 'ann) (list e t)]
      [_ #f]))
  ;; Explicitly typed definitions all become the SAME ordered declaration
  ;; pair consumed by checked-body. Extracting a source ascription here is
  ;; not type inference: BOTH its original term and type still undergo the
  ;; stock source checker, and opaque bodies are checked before sealing.
  (define (ascribed-definition f op name ascribed)
    (match-define (list e t) (ascription-parts ascribed))
    (list (like f (list #'kw-colon name t))
          (like f (list (if (eq? (keyword op) 'define-opaque) #'kw-opaque #'kw-define) name e))))
  (define (lower-top f [has-annotation? #f])
    (match (syntax->list f)
      [(list op _ ...) #:when (eq? (keyword op) 'set!)
       (raise-syntax-error 'pre-pie "set! is only allowed in a local definition sequence" f)]
      [(list op header colon result bodies ...)
       #:when (and (memq (keyword op) '(define define-opaque))
                   (eq? (keyword colon) ':))
       (cond
         [(identifier? header)
          (unless (= (length bodies) 1)
            (raise-syntax-error 'pre-pie "annotated variable definition needs one expression" f))
          (ascribed-definition f op header (like f (list #'kw-ann (car bodies) result)))]
         [else
          (define-values (fn gs) (typed-head header f))
          (ascribed-definition f op fn (typed-abstraction-ascription f gs result bodies))])]
      [(list op (? identifier? name) e)
       #:when (and (memq (keyword op) '(define define-opaque))
                   (not has-annotation?))
       (define a (or (typed-lambda-ascription e)
                     (and (ascription-parts e) e)))
       (if a (ascribed-definition f op name a)
           (list (like f (list (if (eq? (keyword op) 'define-opaque) #'kw-opaque #'kw-define) name e))))]
      [(list op header bodies ...)
       #:when (and (memq (keyword op) '(define define-opaque)) (> (length bodies) 1))
       (list (like f (list (if (eq? (keyword op) 'define-opaque) #'kw-opaque #'kw-define)
                            header (sequence-body bodies f
                                (let ([xs (syntax->list header)]) (if xs (filter identifier? (cdr xs)) '()))))))]
      [(list op items ...)
       #:when (memq (keyword op) '(define define-opaque : record match-define))
       (define canonical
         (case (keyword op)
           [(define) #'kw-define] [(define-opaque) #'kw-opaque] [(:) #'kw-colon]
           [(record) #'kw-record] [(match-define) #'kw-match-define]))
       (list (like f (cons canonical items)))]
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
  (define (extend-visible x shape visible)
    (if (wildcard? x) visible
        (let ([outer (filter (lambda (p) (not (mentions-any? (car p) (list x)))) visible)])
          (if shape (cons (cons x shape) outer) outer))))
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
  ;; Resolve native locals before elaboration. Keep names as fresh canonical
  ;; identities until match/list* have consumed them; only the checked
  ;; source elaborator substitutes values. No textual macro substitution.
  (define (compile-local s locals globals records fuel visible
                         [expected-raw #f] [expected-core #f])
    (define parts (syntax->list s))
    (define op (car parts))
    (define sequence? (eq? (keyword op) 'local-sequence))
    (unless (>= (length parts) (if sequence? 4 3))
      (raise-syntax-error 'pre-pie "let needs binding group and body" s))
    (define pending-block (if sequence? (syntax->list (cadr parts)) '()))
    (unless (and pending-block (andmap identifier? pending-block))
      (raise-syntax-error 'pre-pie "invalid private local binding metadata" s))
    (define args (if sequence? (cddr parts) (cdr parts)))
    (define group (or (syntax->list (car args))
                      (raise-syntax-error 'pre-pie "expected a proper local binding group" s (car args))))
    (define entries
      (for/list ([b group])
        (match (syntax->list b)
          [(list (? identifier? x) e) (list x #f e)]
          [(list (? identifier? x) colon t e)
           #:when (eq? (keyword colon) ':) (list x t e)]
          [_ (raise-syntax-error 'pre-pie "expected [name rhs] or [name : type rhs]" s b)])))
    (define rest (cdr args))
    (define annotated? (and (pair? rest) (eq? (keyword (car rest)) ':)))
    (when (and annotated? (< (length rest) 3))
      (raise-syntax-error 'pre-pie "let result annotation needs a body" s))
    (define raw-result (if annotated? (cadr rest) expected-raw))
    (define bodies (if annotated? (cddr rest) rest))
    (define (finish env vis)
      (define body (sequence-body bodies s (map car env)))
      (cond [annotated?
             (define ty (compile-term raw-result env globals records (sub1 fuel)))
             (like s (list 'ann (compile-expected body raw-result ty env globals records (sub1 fuel) vis) ty))]
            [expected-core
             (compile-expected body raw-result expected-core env globals records (sub1 fuel) vis)]
            [else (compile-term body env globals records (sub1 fuel))]))
    (define (step es env vis next [pending (map car es)])
      (define xs (map car es))
      (define-values (ids inner) (abstract-bind xs env s))
      (define shapes vis)
      (define pairs
        (for/list ([e es] [id ids])
          (match-define (list x t rhs) e)
          (set! shapes (extend-visible x #f shapes))
          (define rhs*
            (parameterize ([current-unavailable-locals
                            (append pending-block
                                    (filter (lambda (x) (not (wildcard? x))) pending)
                                    (current-unavailable-locals))])
             (cond [t
                   (define ty (compile-term t env globals records (sub1 fuel)))
                   (define shape (visible-list-shape t ty (map car env)))
                   (set! shapes (extend-visible x shape shapes))
                   (like rhs (list 'ann (compile-expected rhs t ty env globals records (sub1 fuel) vis) ty))]
                  [else
                   (define compiled (compile-term rhs env globals records (sub1 fuel)))
                   (match (list (syntax->list rhs) (syntax->list compiled))
                     [(list (list a _ raw-ty) (list ca _ core-ty))
                      #:when (and (eq? (keyword a) 'ann) (eq? (syntax-e ca) 'ann)
                                  (not (local-ref a env)) (not (global-ref a globals)))
                      (define shape (visible-list-shape raw-ty core-ty (map car env)))
                      (set! shapes (extend-visible x shape shapes))]
                     [_ (void)])
                   compiled])))
          (list id rhs*)))
      (define body (next inner shapes))
      (if (null? pairs) body (like s (list '#%local-definitions pairs body))))
    (if (eq? (keyword op) 'let)
        (step entries locals visible finish)
        (let loop ([es entries] [env locals] [vis visible])
          (if (null? es) (finish env vis)
              (step (list (car es)) env vis
                    (lambda (inner vis*) (loop (cdr es) inner vis*))
                    (map car es))))))
  (define (compile-expected body raw core locals globals records
                            [fuel 10000] [visible '()])
    (when (zero? fuel) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" body))
    (define (actual? op tag)
      (and (eq? (keyword op) tag)
           (not (local-ref op locals))
           (not (global-ref op globals))))
    (define (plain b) (compile-term b locals globals records (sub1 fuel)))
    (define (prepare v)
      (syntax-property v match-visible-origin visible))
    (define (mark v)
      (syntax-property v match-compiled-result core))
    (match (syntax->list body)
      [(list op _ ...)
       #:when (or (actual? op 'let) (actual? op 'let*) (actual? op 'local-sequence))
       (compile-local body locals globals records fuel visible raw core)]
      [(list op args bodies ...)
       #:when (and (actual? op 'lambda) (pair? bodies) (not (eq? (keyword (car bodies)) ':)))
       (define inner (sequence-body bodies body (append (or (syntax->list args) '()) (map car locals))))
       (define xs (syntax->list args))
       (define info
         (and xs (andmap identifier? xs)
              (match (list (syntax->list raw) (syntax->list core))
                [(list (list rt rg rc) (list ct cg cc))
                 #:when (and (eq? (keyword rt) 'Pi)
                             (memq (syntax-e ct) '(Pi Π)))
                 (define fs (groups rg raw))
                 (define cs (groups cg core #t))
                 (and (= (length fs) (length xs) (length cs))
                      (andmap bound-identifier=? xs (map car fs))
                      (list rc cc fs cs))]
                [(list (list rt rts ... rc) (list ct cts ... cc))
                 #:when (and (eq? (keyword rt) '->)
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
                 #:when (and (eq? (keyword rt) 'Pi)
                             (equal? (syntax->list rg) '()))
                 rc]
                [_ #f])))
       (cond
         [empty-pi-codomain
          (compile-expected inner empty-pi-codomain core locals globals records
                            (sub1 fuel) visible)]
         [(not info) (plain (like body (list op args inner)))]
         [else
           (let ()
             (define-values (ids env) (abstract-bind xs locals body))
             (define raw-result (car info))
             (define core-result (cadr info))
             (define fields (caddr info))
             (define compiled-fields (cadddr info))
             (define dep? (eq? (keyword (car (syntax->list raw))) 'Pi))
             (define mappings
               (if dep? (map cons (map car compiled-fields) ids) '()))
             ;; Each domain is already compiled in its correct preceding
             ;; scope. Future SAME-spelling binders cannot change that shape.
             ;; Conversely a later binding hides an earlier visible shape
             ;; even when the later binding has no recognizable List form.
             (define next-visible
               (for/fold ([vis visible]) ([x xs] [f fields] [cf compiled-fields] [i (in-naturals)])
                 (define shape (visible-list-shape (cadr f)
                   (replace-identities (cadr cf) (take mappings (if dep? i 0)))
                   (append (if dep? (take xs i) '()) (map car locals))))
                 (extend-visible x shape vis)))
             (define result
               (compile-expected inner raw-result
                 (replace-identities core-result mappings) env globals records
                 (sub1 fuel) next-visible))
             (if (null? ids) result (like body (list 'lambda ids result))))])]
      [(list op schema value named branch)
       #:when (actual? op 'with-record)
       (plain (like body (list op schema value named #'kw-colon (mark raw) branch)))]
      [(list op value clause)
       #:when (actual? op 'match)
       (plain (like body (list op (prepare value) #'kw-colon (mark raw) clause)))]
      [(list op value marker result clause)
       #:when (and (actual? op 'match) (eq? (keyword marker) ':))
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
             (or (local-ref anchor locals) (term-ref anchor globals))))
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
                      [(and vv (= (length vv) 3) (eq? (keyword (car vv)) 'ann)
                            (not (local-ref (car vv) locals)) (not (global-ref (car vv) globals)))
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
         (when (eq? (syntax-e op) '#%local-definitions)
           (raise-syntax-error 'pre-pie "private local-definition source marker" op))
         (define tr
           (and (not (local-ref op locals)) (not (global-ref op globals))
                (not (keyword op)) (not (list-mode op))
                (binding-value op)))
         (if (host-transformer? tr)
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
                            (or (local-ref e locals) (term-ref e globals))))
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
       (when (eq? (syntax-e s) '#%local-definitions)
         (raise-syntax-error 'pre-pie "private local-definition source marker" s))
       (or (let ([v (or (local-ref s locals) (global-ref s globals))])
             (and v (like s (syntax-e v))))
           (let ([r (schema-by-name s records)]) (and r (schema-shape r)))
           (let ([v ((discover) s)]) (and v (like s (syntax-e v))))
           (let ([tag (keyword s)]) (and (memq tag atoms) (like s tag)))
           (raise-syntax-error 'pre-pie
             (cond [(mentions-any? s (current-unavailable-locals))
                    "forward or recursive local definition; unbound mathematical name in this RHS"]
                   [(identifier-binding s) "native binding is not a checked mathematical name"]
                   [else "unbound mathematical name"]) s))]
      [else
       (match (syntax->list s)
         [(cons op rest)
          (define head (and (identifier? op)
                            (not (local-ref op locals))
                            (not (global-ref op globals))
                            (keyword op)))
          (when (wildcard? op)
            (raise-syntax-error 'pre-pie "anonymous binding `_` cannot be referenced" op))
          (when (eq? (syntax-e op) '#%refl)
            (raise-syntax-error 'pre-pie "private proof introduction" s))
          (when (eq? (syntax-e op) '#%local-definitions)
            (raise-syntax-error 'pre-pie "private local-definition source marker" op))
          (when (and (identifier? op) (not head)
                     (not (local-ref op locals)) (not (global-ref op globals))
                     (not (math-slot op))
                     (free-identifier=? op #'lambda))
            (raise-syntax-error 'pre-pie "Racket lambda is not mathematical syntax; import Pre-Pie lambda for macro templates" op))
          (when (and (identifier? op) (not head)
                     (not (local-ref op locals)) (not (global-ref op globals))
                     (not (math-slot op))
                     (or (free-identifier=? op #'host-racket-let) (free-identifier=? op #'host-racket-let*)))
            (raise-syntax-error 'pre-pie "Racket let/let* is not mathematical syntax; import Pre-Pie let/let* for macro templates" op))
          (when (and (identifier? op) (not head)
                     (not (local-ref op locals)) (not (global-ref op globals))
                     (not (math-slot op)) (free-identifier=? op #'host-racket-set!))
            (raise-syntax-error 'pre-pie "Racket set! is not mathematical syntax; import Pre-Pie set! for macro templates" op))
          (when (eq? head 'set!)
            (raise-syntax-error 'pre-pie "set! is only allowed before the final result in a local definition sequence" s))
          ;; Expand ordinary native macro transformers, not checked mathematical
          ;; functions or the authentic mathematical syntax tokens themselves.
          (define transformer
            (and (identifier? op)
                 (not (local-ref op locals)) (not (global-ref op globals))
                 (not head) (binding-value op)))
          (cond
            [(and (identifier? op) (not (local-ref op locals)) (not (global-ref op globals))
                  (list-mode op))
             (compile-list rest (list-mode op))]
            [(host-transformer? transformer)
             (define expanded (syntax-local-apply-transformer transformer op 'expression #f s))
             (go (syntax-property expanded macro-source-origin
                                  (or (syntax-property s macro-source-origin) s)))]
            [else
             (match (cons head rest)
               [(list (or 'define 'define-opaque ': 'match-define) _ ...)
                (raise-syntax-error 'pre-pie "local definitions need a final result; a definition is not a mathematical expression"
                                    (or (syntax-property s macro-source-origin) s))]
               [(list (or 'Pi 'Π 'Sigma 'Σ) g body)
                (define fields (groups g s))
                (define-values (ids env) (abstract-bind (map car fields) locals s))
                (define-values (rev domain-env)
                  (for/fold ([rev '()] [scope locals]) ([field fields] [id ids])
                    (define ty (go (cadr field) scope))
                    (values (cons (like (car field) (list id ': ty)) rev)
                            (extend-abstract (car field) id scope))))
                (if (null? fields) (go body domain-env)
                    (like s (list head (reverse rev) (go body domain-env))))]
               [(list (or 'lambda 'λ) _ colon _ _ ...)
                #:when (eq? (keyword colon) ':)
                (go (typed-lambda-ascription s (map car locals)))]
               [(list (or 'let 'let* 'local-sequence) _ ...)
                (compile-local s locals globals records fuel '())]
               [(list (or 'lambda 'λ) params bodies ...)
                (define-values (ids env) (abstract-bind (or (syntax->list params)
                                                    (raise-syntax-error 'pre-pie "expected parameters" s))
                                                locals s))
                (define body (sequence-body bodies s (map car env)))
                (if (null? ids) (go body env)
                    (like s (list head ids (go body env))))]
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
                (like s (list head (go p) (like motive (append ids (list (go (last mm) env)))) b))]
               [(list (or 'Record 'make-record 'make-record/named 'get 'split-record 'with-record) name args ...)
                (define schema (or (and (identifier? name) (not (local-ref name locals))
                                        (not (global-ref name globals)) (schema-by-name name records))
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
                   (go (like s (list* #'kw-make-record name ordered)))]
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
                   #:when (eq? (keyword colon) ':)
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
                #:when (eq? (keyword marker) ':)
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
                (like s (cons head (map go args)))]
               [(list* (? (lambda (n) (memq n specials))) _)
                (raise-syntax-error 'pre-pie "malformed mathematical form" s)]
               [_ (if (null? rest) (go op)
                      (like s (map go (cons op rest))))])])]
         [_ (raise-syntax-error 'pre-pie "expected a mathematical expression" s)])])))

(define-syntax (checked-body stx)
  (syntax-case stx ()
    [(_ bundle (module-term ...) form ...)
     (let ()
       (define declared (syntax->list #'(module-term ...)))
       (define globals '())
       (define demanded '())
       (define (demand-slot rt hint)
         (or (for/or ([p demanded])
               (and (free-identifier=? rt (car p)) (cdr p)))
             (let ([key (fresh hint)])
               (set! demanded (append demanded (list (cons rt key))))
               key)))
       (define (demand id)
         (when (ormap (lambda (x) (free-identifier=? x id)) declared)
           (raise-syntax-error 'pre-pie "forward or recursive mathematical declaration" id))
         (define rt (math-slot id))
         (and rt (demand-slot rt id)))
       (define (import-schema id)
         (define b (binding-value id))
         (and (exported-schema? b)
              (match (syntax->list (exported-schema-payload b))
                [(list ctor labels shape ids types refs)
                 ;; Anchor the provider closure even for a schema-only import.
                 (demand-slot ctor id)
                 (define mapping
                   (for/list ([ref (syntax->list refs)])
                     (match-define (list old slot) (syntax->list ref))
                     (cons old (demand-slot slot id))))
                 ;; Refresh only lexical core names; the compiled shape is never
                 ;; re-expanded as source or reconstructed by spelling.
                 (define fresh-map (make-hasheq))
                 (define (inst t)
                   (cond [(identifier? t)
                          (or (for/or ([p mapping])
                                (and (eq? (syntax-e t) (syntax-e (car p))) (cdr p)))
                              (and (not (symbol-interned? (syntax-e t)))
                                   (hash-ref! fresh-map (syntax-e t) (lambda () (fresh t))))
                              t)]
                         [(syntax->list t) => (lambda (xs) (like t (map inst xs)))]
                         [else t]))
                 (schema id #f (syntax->datum labels) (inst shape)
                         (map inst (syntax->list ids)) (map inst (syntax->list types)))])))
       ;; Preserve the baseline's internal core library closure order.
       ;; Small product operations are filtered below unless referenced.
       (define builtins (list #'refl #'null-type #'null-value #'pie-pair #'pie-first #'pie-second #'pie-cons #'pie-car #'pie-cdr))
       (for ([id builtins])
         (set! globals (cons (cons id (demand id)) globals)))
       (define optional-slots
         (map math-slot (drop builtins 3)))
       (define records '())
       (define out '())
       (define keys '())
       (parameterize ([discover demand] [discover-schema import-schema])
       (let loop ([fs (syntax->list #'(form ...))])
         (unless (null? fs)
           (define f (car fs))
           (syntax-case f ()
             [(record _ ...)
              (eq? (keyword #'record) 'record)
              (let ()
                (define-values (ctor name fields accessors) (record-info f))
                (define introduced (list* ctor name accessors))
                (when (or (check-duplicates introduced free-identifier=?)
                          (ormap (lambda (x) (namespace-ref x globals records)) introduced)
                          (identifier-binding name))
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
              (eq? (keyword #'md) 'match-define)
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
                       (cond [(and vv (= (length vv) 3) (eq? (keyword (car vv)) 'ann)
                            (not (global-ref (car vv) globals)))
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
              (and (eq? (keyword #'colon) ':) (identifier? #'decl) (pair? (cdr fs)))
              (let ()
                (define def (cadr fs))
                (define pp (syntax->list def))
                (unless (and pp (= (length pp) 3) (memq (keyword (car pp)) '(define define-opaque)))
                  (raise-syntax-error 'pre-pie "annotation must be followed by its definition" f))
                (define-values (name body)
                  (if (identifier? (cadr pp))
                      (values (cadr pp) (caddr pp))
                      (match (syntax->list (cadr pp))
                        [(cons (? identifier? x) args)
                         (values x (like def (list #'kw-lambda args (caddr pp))))]
                        [_ (raise-syntax-error 'pre-pie "bad definition header" def)])))
                (unless (bound-identifier=? name #'decl)
                  (raise-syntax-error 'pre-pie "definition name does not match annotation" def))
                (when (namespace-ref name globals records) (raise-syntax-error 'pre-pie "duplicate mathematical/type binding" f name))
                (define-values (nn ignored) (bind (list name) '() f))
                (define key (car nn))
                (define ty* (compile-term #'ty '() globals records))
                (define e* (compile-expected body #'ty ty* '() globals records))
                (set! out (list* (like def (list (keyword (car pp)) key e*)) (like f (list ': key ty*)) out))
                (set! globals (cons (cons name key) globals))
                (set! keys (cons key keys))
                (loop (cddr fs)))]
             [_ (raise-syntax-error 'pre-pie "expected record or annotated definition" f)]))))
       (define (mentioned? key)
         (define (walk t)
           (cond [(identifier? t) (eq? (syntax-e t) (syntax-e key))]
                 [(syntax->list t) => (lambda (xs) (ormap walk xs))]
                 [else #f]))
         (ormap walk out))
       (define chosen
         (filter (lambda (p)
                   (or (not (ormap (lambda (slot) (free-identifier=? slot (car p))) optional-slots))
                       (mentioned? (cdr p))))
                 demanded))
       ;; Export frozen core schema data, with all external core names
       ;; explicitly mapped to their checked runtime slots. No provider macro
       ;; is run again when this schema is used by a consumer.
       (define all-refs
         (append (for/list ([p demanded]) (cons (cdr p) (car p)))
                 (for/list ([p globals] #:when (math-slot (car p)))
                   (cons (cdr p) (math-slot (car p))))))
       (define schema-definitions
         (for/list ([entry (reverse records)])
           (define r (cdr entry))
           (define (used? key)
             (define (walk t)
               (cond [(identifier? t) (eq? (syntax-e t) (syntax-e key))]
                     [(syntax->list t) => (lambda (xs) (ormap walk xs))]
                     [else #f]))
             (or (walk (schema-shape r)) (ormap walk (schema-types r))))
           (define refs
             (remove-duplicates
              (filter (lambda (p) (used? (car p))) all-refs)
              (lambda (a b) (eq? (syntax-e (car a)) (syntax-e (car b))))))
           (with-syntax ([name (schema-type-name r)]
                         [payload (like (schema-type-name r)
                                    (list (math-slot (schema-ctor r))
                                          (schema-labels r) (schema-shape r)
                                          (schema-ids r) (schema-types r)
                                          (map (lambda (p) (list (car p) (cdr p))) refs)))])
             #'(define-syntax name (exported-schema (quote-syntax payload))))))
       (with-syntax ([(schema-definition ...) schema-definitions]
                     [(checked-import ...) (map car chosen)]
                     [(key ...) (reverse keys)]
                     [(import-key ...) (map cdr chosen)]
                     [(normal ...) (reverse out)])
         #'(begin
             (define bundle
               (initialize (list checked-import ...) '(import-key ...) '(key ...)
                           (list (quote-syntax normal) ...)))
             schema-definition ...)))]))

(begin-for-syntax
  (define (source-head-name header)
    (cond [(identifier? header) header]
          [(syntax->list header) =>
           (lambda (xs) (and (pair? xs) (source-head-name (car xs))))]
          [else #f]))
  (define (source-declared-names f)
    (match (syntax->list f)
      [(list op header _ ...)
       #:when (memq (keyword op) '(define define-opaque :))
       (define name (source-head-name header))
       (if name (list name) '())]
      [(list op ctor fields flag name)
       #:when (and (eq? (keyword op) 'record) (identifier? ctor) (identifier? name))
       ;; This early guard examines only declaration names. In particular
       ;; a renamed colon in fields is resolved later, after native require.
       (define labels
         (filter values
           (for/list ([field (or (syntax->list fields) '())])
             (match (syntax->list field)
               [(cons (? identifier? label) _) label] [_ #f]))))
       (list* ctor name
              (for/list ([label labels])
                (like ctor (string->symbol
                             (format "~a-~a" (syntax-e ctor) (syntax-e label))))))]
      [(list op pat _ ...) #:when (eq? (keyword op) 'match-define)
       (match (syntax->list pat)
         [(cons _ xs) (filter identifier? xs)] [_ '()])]
      [_ '()]))
  (define (reject-directive-shadow names)
    (for ([name names])
      (when (native-directive? name)
        (raise-syntax-error 'pre-pie
          "native module directive cannot be shadowed by a mathematical declaration" name)))))

(define-syntax (prepare-math stx)
  (syntax-case stx ()
    [(_ body ...)
     (let ()
       (define terms '())
       (define source (syntax->list #'(body ...)))
       (define declared (append-map source-declared-names source))
       (for ([form source])
         (define fs (syntax->list form))
         (when (and fs (pair? fs)
                    (memq (keyword (car fs)) '(define define-opaque : record match-define))
                    (ormap (lambda (n) (bound-identifier=? n (car fs))) declared))
           (raise-syntax-error 'pre-pie
             "top-level declaration token is shadowed; use a distinct imported alias for that syntax" (car fs))))
       (for* ([raw source]
              [f (lower-top raw
                    (and (pair? terms)
                         (match (syntax->list (car terms))
                           [(list op _ _) (eq? (keyword op) ':)]
                           [_ #f])))])
         (set! terms (cons f terms)))
       ;; Native module imports have already expanded. Mathematical top-level
       ;; annotations, lambda aliases, constructors and names see their
       ;; actual lexical origins now, not a speculative require parser.
       (define exported
         (append-map
          (lambda (t)
            (match (syntax->list t)
              [(list op _ ...) #:when (eq? (keyword op) 'record)
               (define-values (ctor _name _fields accessors) (record-info t))
               (cons ctor accessors)]
              [(list op pat _) #:when (eq? (keyword op) 'match-define)
               (match (syntax->list pat)
                 [(cons _ xs) (unless (andmap identifier? xs)
                                (raise-syntax-error 'pre-pie "bad pattern binder" t pat))
                              (filter (lambda (x) (not (wildcard? x))) xs)]
                 [_ (raise-syntax-error 'pre-pie "bad pattern" t pat)])]
              [(list op name _) #:when (eq? (keyword op) ':) (list name)]
              [_ '()]))
          (reverse terms)))
       (reject-directive-shadow exported)
       (define duplicate (check-duplicates exported free-identifier=?))
       (when duplicate
         (raise-syntax-error 'pre-pie "duplicate mathematical binding" stx duplicate))
       (define ctor-schemas
         (for/list ([t (reverse terms)]
                    #:when (let ([xs (syntax->list t)])
                             (and (pair? xs) (eq? (keyword (car xs)) 'record))))
           (define-values (ctor name _fields _accessors) (record-info t))
           (cons ctor name)))
       (define slots (generate-temporaries exported))
       (define bindings
         (for/list ([id exported] [slot slots])
           (define record-entry (for/or ([p ctor-schemas])
                                  (and (free-identifier=? (car p) id) p)))
           (with-syntax ([term-id id] [slot slot])
             (if record-entry
                 (with-syntax ([schema-id (cdr record-entry)])
                   #'(define-syntax term-id
                       (record-constructor (quote-syntax slot) (quote-syntax schema-id))))
                 #'(define-syntax term-id (math-binding (quote-syntax slot)))))))
       (with-syntax ([(slot ...) slots] [(binding ...) bindings]
                     [(form ...) (reverse terms)] [(term-id ...) exported]
                     [(index ...) (range (length exported))])
         #'(begin
             binding ...
             (checked-body checked-bundle (term-id ...) form ...)
             (define-values (slot) (list-ref checked-bundle index)) ...)))]))

(define-syntax (pie-module-begin stx)
  (syntax-case stx ()
    [(_ body ...)
     (let ()
       (define host '())
       (define terms '())
       (define original (syntax->list #'(body ...)))
       (reject-directive-shadow (append-map source-declared-names original))
       (for ([f original])
         (match (syntax->list f)
           [(cons op items)
            (cond
              [(eq? (syntax-e op) 'imports) (raise-syntax-error 'pre-pie "use native require" f)]
              [(native-directive? op) (set! host (cons f host))]
              [else (set! terms (cons f terms))])]
           [_ (raise-syntax-error 'pre-pie "invalid module form" f)]))
       (with-syntax ([(host ...) (reverse host)] [(form ...) (reverse terms)])
         #'(#%module-begin host ... (prepare-math form ...))))]))
