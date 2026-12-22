#lang racket/base
(require racket/list
         (only-in "../../../../private/check.rkt" elaborate)
         (only-in "../../../../private/normalize.rkt" call-with-budget)
         (for-syntax racket/base racket/list racket/match syntax/apply-transformer))
(provide (rename-out [pie-module-begin #%module-begin])
         require provide rename-in rename-out prefix-in only-in all-from-out submod file
         define-syntax-rule refl)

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
  (call-with-budget 100000000 (lambda () (elaborate (collect next))))
  (map (lambda (key) (term next key)) keys))

;; Only this checked implementation uses the kernel's private introduction.
;; The public binding is an ordinary, transparent checked term descriptor.
(define refl-key (gensym 'refl))
(define refl
  (car (initialize '() '() (list refl-key)
                   (list (datum->syntax #f `(: ,refl-key (Pi ([A : U] [x : A]) (Id A x x))))
                         (datum->syntax #f `(define ,refl-key (lambda (A x) refl)))))))

(begin-for-syntax
  (define atoms '(U Word))
  (define specials '(Pi Π Sigma Σ lambda λ J split Pair pack cons car cdr Id -> → ann))
  (define (like s d) (datum->syntax s d s s))
  (define (fresh s) (like s (gensym (syntax-e s))))
  (define (local-ref x env)
    (for/or ([p env]) (and (bound-identifier=? x (car p)) (cdr p))))
  (define (global-ref x env)
    (for/or ([p env]) (and (free-identifier=? x (car p)) (cdr p))))
  (define (bind ids env at)
    (unless (and (andmap identifier? ids)
                 (not (check-duplicates ids bound-identifier=?))
                 (not (ormap (lambda (x) (memq (syntax-e x) (append atoms specials '(: #%refl Record make-record make-record/named get split-record record imports require provide define define-opaque)))) ids)))
      (raise-syntax-error 'pre-pie "invalid or duplicate mathematical binders" at))
    (define fresh-ids (map fresh ids))
    (values fresh-ids (append (map cons ids fresh-ids) env)))
  (define (groups s at)
    (define fs (syntax->list s))
    (unless fs (raise-syntax-error 'pre-pie "expected a proper telescope" at s))
    (for/list ([f fs])
      (syntax-case f ()
        [(name colon type)
         (and (identifier? #'name) (eq? (syntax-e #'colon) ':))
         (list #'name #'type)]
        [_ (raise-syntax-error 'pre-pie "expected [name : type]" at f)])))
  (define (compile-term s locals globals records [fuel 10000])
    (when (zero? fuel) (raise-syntax-error 'pre-pie "surface expansion budget exhausted" s))
    (define (go t [local locals] [global globals] [rs records])
      (compile-term t local global rs (sub1 fuel)))
    (define (names raw n)
      (define ids (syntax->list raw))
      (unless (and ids (= (length ids) n) (andmap identifier? ids))
        (raise-syntax-error 'pre-pie "bad binder group" s raw))
      ids)
    (cond
      [(identifier? s)
       (when (eq? (syntax-e s) '#%refl)
         (raise-syntax-error 'pre-pie "private proof introduction" s))
       (or (and (memq (syntax-e s) atoms) s)
           (let ([v (or (local-ref s locals) (global-ref s globals))])
             (and v (like s (syntax-e v))))
           (raise-syntax-error 'pre-pie "unbound mathematical name" s))]
      [else
       (match (syntax->list s)
         [(cons op rest)
          (define head (syntax-e op))
          (when (eq? head '#%refl)
            (raise-syntax-error 'pre-pie "private proof introduction" s))
          ;; Invoke native syntax transformers with Racket's introduction scope.
          (define transformer
            (and (identifier? op)
                 (not (local-ref op locals)) (not (global-ref op globals))
                 (not (memq head (append atoms specials '(Record make-record make-record/named get split-record))))
                 (syntax-local-value op (lambda () #f))))
          (cond
            [(procedure? transformer)
             (go (syntax-local-apply-transformer transformer op 'expression #f s))]
            [else
             (match (cons head rest)
               [(list (or 'Pi 'Π 'Sigma 'Σ) g body)
                (define fields (groups g s))
                (when (and (null? fields) (memq head '(Sigma Σ)))
                  (raise-syntax-error 'pre-pie "nonempty Sigma required" s))
                (define-values (ids env) (bind (map car fields) locals s))
                (define nested
                  (for/list ([field fields] [id ids] [i (in-naturals)])
                    (like (car field) (list id ': (go (cadr field)
                                                   (append (take (map cons (map car fields) ids) i) locals))))))
                (if (null? fields) (go body env)
                    (like s (list op nested (go body env))))]
               [(list (or 'lambda 'λ) params body)
                (define-values (ids env) (bind (or (syntax->list params)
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
               [(list (or 'Record 'make-record 'make-record/named 'get 'split-record) name args ...)
                (define schema (or (and (identifier? name) (global-ref name records))
                                   (raise-syntax-error 'pre-pie "unknown record" s name)))
                ;; Schema stores a scoped expansion in the definition context.
                (define labels (car schema))
                (define shape (cdr schema))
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
                   (define reverse-values (reverse (map go vals)))
                   (like s (list 'ann (foldl (lambda (v acc) (like s (list 'pack v acc)))
                                             (car reverse-values) (cdr reverse-values)) shape))]
                  [(list 'get value label)
                   (define i (index-of labels (syntax-e label)))
                   (unless i (raise-syntax-error 'pre-pie "unknown field" s label))
                   (define p0 (like s (list 'ann (go value) shape)))
                   (define ps (for/fold ([p p0]) ([_ (in-range i)]) (like s (list 'cdr p))))
                   (if (= i (sub1 len)) ps (like s (list 'car ps)))]
                  [(list 'split-record value named motive body)
                   (unless (= len 2) (raise-syntax-error 'pre-pie "split-record currently requires two fields" s))
                   (define pairs (or (syntax->list named) '()))
                   (define xs
                     (for/list ([q pairs] [lab (in-list labels)])
                       (match (syntax->list q)
                         [(list a b)
                          (unless (eq? (syntax-e a) lab) (raise-syntax-error 'pre-pie "field order mismatch" s a))
                          b]
                         [_ (raise-syntax-error 'pre-pie "bad named field" s q)])))
                   (unless (= (length pairs) len) (raise-syntax-error 'pre-pie "named field count mismatch" s named))
                   (match (syntax->list motive)
                     [(list z m)
                      (define-values (zs ez) (bind (list z) locals s))
                      (define-values (ys ey) (bind xs locals s))
                      (like s (list 'split (like s (list 'ann (go value) shape))
                                     (like motive (list (car zs) (go m ez)))
                                     (like s (list ys (go body ey)))))]
                     [_ (raise-syntax-error 'pre-pie "bad named-split motive" s motive)])]
                  [_ (raise-syntax-error 'pre-pie "malformed record operation" s)])]
               [(list (? (lambda (n) (memq n (append specials '(Record make-record make-record/named get split-record))))))
                (raise-syntax-error 'pre-pie "malformed mathematical form" s)]
               [(list* (? (lambda (n) (memq n '(Pair pack cons car cdr Id -> → ann)))) args)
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
       (define imports (if (ormap (lambda (id) (free-identifier=? id #'refl)) given)
                           given (cons #'refl given)))
       (define-values (import-keys _) (bind imports '() stx))
       (define globals (map cons imports import-keys))
       (define records '())
       (define out '())
       (define keys '())
       (let loop ([fs (syntax->list #'(form ...))])
         (unless (null? fs)
           (define f (car fs))
           (syntax-case f ()
             [(record name gs)
              (and (eq? (syntax-e #'record) 'record) (identifier? #'name))
              (let ()
                (when (global-ref #'name records)
                  (raise-syntax-error 'pre-pie "duplicate record template" f #'name))
                (define fields (groups #'gs f))
                (unless (pair? fields) (raise-syntax-error 'pre-pie "empty record" f))
                (define-values (ids env) (bind (map car fields) '() f))
                (define renamed (map cons (map car fields) ids))
                (define tys
                  (for/list ([fi fields] [i (in-naturals)])
                    (compile-term (cadr fi) (take renamed i) globals records)))
                (define early (map (lambda (id ty) (list id ': ty)) (drop-right ids 1) (drop-right tys 1)))
                (define shape (if (null? early) (last tys) (like f (list 'Sigma early (last tys)))))
                ;; Formation must be checked even if the record is unused.
                ;; An identity at (-> shape shape) works for small and large
                ;; types, unlike claiming every shape inhabits U.
                (define witness (fresh #'name))
                (define arg (fresh #'name))
                (set! out
                      (list* (like f (list 'define witness (list 'lambda (list arg) arg)))
                             (like f (list ': witness (list '-> shape shape)))
                             out))
                (set! records (cons (cons #'name (cons (map syntax-e (map car fields)) shape)) records))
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
                (when (global-ref name globals) (raise-syntax-error 'pre-pie "duplicate mathematical binding" f name))
                (define-values (nn ignored) (bind (list name) '() f))
                (define key (car nn))
                (define ty* (compile-term #'ty '() globals records))
                (define e* (compile-term body '() globals records))
                (set! out (list* (like def (list (car pp) key e*)) (like f (list ': key ty*)) out))
                (set! globals (cons (cons name key) globals))
                (set! keys (cons key keys))
                (loop (cddr fs)))]
             [_ (raise-syntax-error 'pre-pie "expected record or annotated definition" f)])))
       (with-syntax ([(checked-import ...) imports]
                     [(key ...) (reverse keys)]
                     [(import-key ...) import-keys]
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
       (for ([f (syntax->list #'(body ...))])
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
         (for/list ([t (reverse terms)]
                    #:when (syntax-case t () [(colon name ty) (eq? (syntax-e #'colon) ':)] [_ #f]))
           (syntax-case t () [(_ name _) #'name])))
       (with-syntax ([(host ...) (reverse host)] [(import ...) imports]
                     [(form ...) (reverse terms)] [(term-id ...) exported]
                     [(index ...) (range (length exported))])
         #'(#%module-begin host ...
             (define checked-bundle (checked-body (import ...) form ...))
             (define-values (term-id) (list-ref checked-bundle index)) ...)))]))
