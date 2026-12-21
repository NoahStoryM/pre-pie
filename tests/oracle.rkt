#lang racket/base
(require racket/list racket/match)
(provide oracle-normalize program->oracle)

;; Standalone oracle: named terms, eager alpha-refresh, and individual
;; leftmost outermost substitution steps. No dependency on core/checker.
;; Input fixtures are ASCII core-like surface terms known to have checked.
(define (surface x)
  (match x
    [(list '-> a ... r)
     (foldr (lambda (x b) `(Pi ,(gensym 'unused) ,(surface x) ,b))
            (surface r) a)]
    [(list (and k (or 'Pi 'Sigma)) domains b)
     (foldr (lambda (d b) `(,k ,(first d) ,(surface (third d)) ,b))
            (surface b) domains)]
    [(list 'Pair a b) `(Sigma ,(gensym 'unused) ,(surface a) ,(surface b))]
    [(list (or 'pack 'cons) a b) `(pack ,(surface a) ,(surface b))]
    [(list 'split p (list z m) (list (list x y) b))
     `(split ,(surface p) ,z ,(surface m) ,x ,y ,(surface b))]
    [(list 'Id a l r) (list 'Id (surface a) (surface l) (surface r))]
    [(list 'J p (list y q m) k) (list 'J (surface p) y q (surface m) (surface k))]
    [(list 'ann e _) (surface e)]
    [(list 'lambda names b)
     (foldr (lambda (x b) `(lam ,x ,b)) (surface b) names)]
    [(list operator a ...)
     (foldl (lambda (a f) `(app ,f ,(surface a))) (surface operator) a)]
    [_ x]))

(define (close t var-ref)
  (match t
    [(list 'Id a l r) (list 'Id (close a var-ref) (close l var-ref) (close r var-ref))]
    [(list 'J p y q m k)
     (define yy (gensym y))
     (define qq (gensym q))
     (list 'J (close p var-ref) yy qq (close m (hash-set (hash-set var-ref y yy) q qq))
           (close k var-ref))]
    [(list 'pack a b) `(pack ,(close a var-ref) ,(close b var-ref))]
    [(list 'split p z m x y b)
     (define zz (gensym z))
     (define xx (gensym x))
     (define yy (gensym y))
     `(split ,(close p var-ref) ,zz ,(close m (hash-set var-ref z zz))
             ,xx ,yy ,(close b (hash-set (hash-set var-ref x xx) y yy)))]
    [(list (and k (or 'Pi 'Sigma)) x a b)
     (define x* (gensym x))
     `(,k ,x* ,(close a var-ref) ,(close b (hash-set var-ref x x*)))]
    [(list 'lam x b)
     (define x* (gensym x))
     `(lam ,x* ,(close b (hash-set var-ref x x*)))]
    [(list 'app f a) `(app ,(close f var-ref) ,(close a var-ref))]
    [_ (hash-ref var-ref t t)]))

(define (substitute t x expression)
  ;; Alpha-refresh all binders first. The old local identity remains usable
  ;; for the free occurrences of the binder removed by beta.
  (let rec ([t (close t (hasheq))])
    (match t
      [(list 'Id a l r) (list 'Id (rec a) (rec l) (rec r))]
      [(list 'J p y q m k) (list 'J (rec p) y q (rec m) (rec k))]
      [(list 'pack a b) `(pack ,(rec a) ,(rec b))]
      [(list 'split p z m x y b) `(split ,(rec p) ,z ,(rec m) ,x ,y ,(rec b))]
      [(list (and k (or 'Pi 'Sigma)) y a b) `(,k ,y ,(rec a) ,(rec b))]
      [(list 'lam y b) `(lam ,y ,(rec b))]
      [(list 'app f a) `(app ,(rec f) ,(rec a))]
      [_ (if (eq? t x) expression t)])))

(define (program->oracle declarations)
  (for/fold ([defs (hasheq)]) ([d (in-list declarations)])
    (match d
      [(list 'define (list f params ...) body)
       (hash-set defs f (close (surface `(lambda ,params ,body)) (hasheq)))]
      [(list 'define (? symbol? x) body)
       (hash-set defs x (close (surface body) (hasheq)))]
      [_ defs])))

(define (oracle-normalize e defs)
  (define (attempt t)
    (match t
      [(list 'app (list 'lam x b) a) (substitute b x a)]
      [(list 'Id a l r)
       (cond [(attempt a) => (lambda (next) (list 'Id next l r))]
             [(attempt l) => (lambda (next) (list 'Id a next r))]
             [(attempt r) => (lambda (next) (list 'Id a l next))]
             [else #f])]
      [(list 'J 'refl _ _ _ k) k]
      [(list 'J p y q m k)
       (cond [(attempt p) => (lambda (next) (list 'J next y q m k))]
             [(attempt m) => (lambda (next) (list 'J p y q next k))]
             [(attempt k) => (lambda (next) (list 'J p y q m next))]
             [else #f])]
      [(list 'app f a)
       (cond [(attempt f) => (lambda (next) `(app ,next ,a))]
             [(attempt a) => (lambda (next) `(app ,f ,next))]
             [else #f])]
      [(list 'pack a b)
       (cond [(attempt a) => (lambda (next) `(pack ,next ,b))]
             [(attempt b) => (lambda (next) `(pack ,a ,next))]
             [else #f])]
      [(list 'split (list 'pack a b) _ _ x y k)
       (substitute (substitute k y b) x a)]
      [(list 'split p z m x y k)
       (cond [(attempt p) => (lambda (next) `(split ,next ,z ,m ,x ,y ,k))]
             [(attempt m) => (lambda (next) `(split ,p ,z ,next ,x ,y ,k))]
             [(attempt k) => (lambda (next) `(split ,p ,z ,m ,x ,y ,next))]
             [else #f])]
      [(list (and k (or 'Pi 'Sigma)) x a b)
       (cond [(attempt a) => (lambda (next) `(,k ,x ,next ,b))]
             [(attempt b) => (lambda (next) `(,k ,x ,a ,next))]
             [else #f])]
      [(list 'lam x b)
       (cond [(attempt b) => (lambda (next) `(lam ,x ,next))] [else #f])]
      [_ (define d (hash-ref defs t #f))
         (and d (close d (hasheq)))]))
  (define nf
    (let loop ([t (close (surface e) (hasheq))] [fuel 10000])
      (when (zero? fuel) (error 'oracle "reduction budget exhausted"))
      (define next (attempt t))
      (if next (loop next (sub1 fuel)) t)))
  ;; The differential corpus uses no global named xN; compare canonical
  ;; named readback here, not the implementation's de Bruijn representation.
  (define serial 0)
  (define (next-name)
    (set! serial (add1 serial))
    (string->symbol (format "x~a" serial)))
  (let output ([t nf] [table (hasheq)])
    (match t
      [(list 'app f a) (list (output f table) (output a table))]
      [(list 'Id a l r) (list 'Id (output a table) (output l table) (output r table))]
      [(list 'J p y q m k)
       (define pp (output p table))
       (define yy (next-name))
       (define qq (next-name))
       (list 'J pp (list yy qq (output m (hash-set (hash-set table y yy) q qq)))
             (output k table))]
      [(list 'pack a b) (list 'pack (output a table) (output b table))]
      [(list 'split p z m x y k)
       (define pp (output p table))
       (define zz (next-name))
       (define mm (output m (hash-set table z zz)))
       (define xx (next-name))
       (define yy (next-name))
       (list 'split pp (list zz mm)
             (list (list xx yy) (output k (hash-set (hash-set table x xx) y yy))))]
      [(list (and k (or 'Pi 'Sigma)) x a b)
       (define y (next-name))
       (list k (list (list y ': (output a table))) (output b (hash-set table x y)))]
      [(list 'lam x b)
       (define y (next-name))
       (list 'lambda (list y) (output b (hash-set table x y)))]
      [_ (hash-ref table t t)])))
