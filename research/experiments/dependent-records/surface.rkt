#lang racket/base
(require racket/match racket/list racket/port)
(provide expand-records)

;; Deliberately experimental datum adapter, not #lang or module opacity.
;; Every generated declaration is passed to the existing stock checker.
(define (expand-records forms #:context [context '()])
  (define templates (make-hasheq))
  (define used (make-hasheq))
  (define globals (make-hasheq))
  (define (register-global f)
    (match f
      [(list (or 'define 'define-opaque) (or (? symbol? name) (cons (? symbol? name) _)) _)
       (hash-set! globals name #t)]
      [_ (void)]))
  (for-each register-global context)
  (define strict-names? (make-parameter #f))
  (define (visit d)
    (cond [(symbol? d) (hash-set! used d #t)]
          [(pair? d) (visit (car d)) (visit (cdr d))]))
  (for-each visit forms)
  (for-each visit context)
  (define reserved '(U Word Pair Pi Π Sigma Σ pack cons split car cdr Id refl J lambda λ -> → ann : define define-opaque Record make-record get record))
  (define (name? x) (and (symbol? x) (not (memq x reserved))))
  (define serial 0)
  (define (fresh)
    (let loop ()
      (set! serial (add1 serial))
      (define name (string->symbol (format "generated-record-binder-~a" serial)))
      (if (hash-has-key? used name) (loop)
          (begin (hash-set! used name #t) name))))
  (define (extend e xs)
    (unless (and (andmap name? xs) (not (check-duplicates xs)))
      (error 'records "invalid or duplicate binders: ~e" xs))
    (define names (map (lambda (_) (fresh)) xs))
    (values names (for/fold ([e e]) ([x xs] [y names]) (hash-set e x y))))
  (define active (make-parameter '()))
  (define (schema head e)
    (define-values (name args)
      (match head
        [(? symbol?) (values head '())]
        [(cons (? symbol? name) args)
         (values name (parameterize ([strict-names? #t])
                        (map (lambda (a) (expand a e)) args)))]
        [_ (error 'records "invalid record instance: ~e" head)]))
    (when (memq name (active)) (error 'records "recursive record template ~e" name))
    (match-define (cons params fields)
      (hash-ref templates name (lambda () (error 'records "unknown record ~e" name))))
    (unless (= (length params) (length args)) (error 'records "template arity: ~e" head))
    (define initial (for/hasheq ([p params] [a args]) (values p a)))
    (define-values (fields* _)
      (parameterize ([active (cons name (active))])
        (for/fold ([bs '()] [e initial]) ([field fields])
          (match-define (list x ': t) field)
          (define a (expand t e))
          (define y (fresh))
          (values (cons (list y ': a) bs) (hash-set e x y)))))
    (define bs (reverse fields*))
    (define ts (caddr (last bs)))
    (define early (drop-right bs 1))
    (values (if (null? early) ts `(Sigma ,early ,ts)) (map car fields)))
  (define (expand t e)
    (match t
      [(? symbol?)
       (hash-ref e t
                 (lambda ()
                   (when (and (strict-names?) (not (memq t reserved))
                              (not (hash-has-key? globals t)))
                     (error 'records "unbound name ~a" t))
                   t))]
      [`(Record ,head) (define-values (a fields) (schema head e)) a]
      [`(make-record ,head ,xs ...)
       (define-values (a fields) (schema head e))
       (unless (= (length fields) (length xs)) (error 'records "constructor arity"))
       (define vs (reverse (map (lambda (x) (expand x e)) xs)))
       `(ann ,(for/fold ([r (car vs)]) ([v (in-list (cdr vs))]) `(pack ,v ,r)) ,a)]
      [`(get ,head ,r ,label)
       (define-values (a fields) (schema head e))
       (define i (index-of fields label))
       (unless i (error 'records "unknown field ~e" label))
       (define path (for/fold ([r `(ann ,(expand r e) ,a)]) ([_ (in-range i)]) `(cdr ,r)))
       (if (= i (sub1 (length fields))) path `(car ,path))]
      [(list (and op (or 'Pi 'Sigma 'Π 'Σ)) fields body)
       (unless (and (pair? fields) (not (check-duplicates (map car fields))))
         (error 'records "empty or duplicate Pi/Sigma binders"))
       (define-values (bs env)
         (for/fold ([bs '()] [env e]) ([field fields])
           (match-define (list x ': t) field)
           (define a (expand t env))
           (define-values (ys env*) (extend env (list x)))
           (values (cons (list (car ys) ': a) bs) env*)))
       `(,op ,(reverse bs) ,(expand body env))]
      [(list (or 'lambda 'λ) xs body)
       (define-values (ys e*) (extend e xs))
       `(lambda ,ys ,(expand body e*))]
      [`(J ,q (,x ,p ,m) ,k)
       (define-values (ys e*) (extend e (list x p)))
       `(J ,(expand q e) (,@ys ,(expand m e*)) ,(expand k e))]
      [`(split ,p (,z ,m) ((,x ,y) ,b))
       (define-values (zs e*) (extend e (list z)))
       (define-values (ys e**) (extend e (list x y)))
       `(split ,(expand p e) (,@zs ,(expand m e*)) (,ys ,(expand b e**)))]
      [(? list?) (map (lambda (x) (expand x e)) t)]
      [_ t]))
  (reverse
   (for/fold ([out '()]) ([f forms])
     (match f
       [`(record ,head ,fields)
        (define-values (name params)
          (match head [(? symbol?) (values head '())] [(cons (? symbol? n) ps) (values n ps)]))
        (define labels (map car fields))
        (when (or (null? labels) (check-duplicates (append params labels))
                  (not (andmap name? (cons name (append params labels)))) (hash-has-key? templates name))
          (error 'records "duplicate, empty, or malformed record template ~e" name))
        (hash-set! templates name (cons params fields))
        ;; Check spelling and lexical order at declaration, even when a
        ;; template is never expanded by a user program. Type formation
        ;; still belongs to the stock checker at each instantiation.
        (define placeholders (map (lambda (_) (fresh)) params))
        (define (occurs? v d)
          (or (eq? v d) (and (pair? d) (or (occurs? v (car d)) (occurs? v (cdr d))))))
        (parameterize ([strict-names? #t])
          (let-values ([(shape names)
                        (schema (cons name params)
                                (for/hasheq ([p params] [v placeholders]) (values p v)))])
            ;; Do not silently erase a term supplied as a template argument.
            (for ([p params] [v placeholders])
              (unless (occurs? v shape) (error 'records "unused record parameter ~a" p)))))
        out]
       [(list (and op (or 'define 'define-opaque)) (cons name params) body)
        (define-values (ys e) (extend (hasheq) params))
        (define body* (expand body e))
        (register-global f)
        (cons `(,op (,name ,@ys) ,body*) out)]
       [_ (define f* (expand f (hasheq)))
          (register-global f)
          (cons f* out)]))))
