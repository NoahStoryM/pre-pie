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
    [(list 'Pi domains b)
     (foldr (lambda (d b) `(Pi ,(first d) ,(surface (third d)) ,b))
            (surface b) domains)]
    [(list 'Pair a b) `(Pair ,(surface a) ,(surface b))]
    [(list 'ann e _) (surface e)]
    [(list 'lambda names b)
     (foldr (lambda (x b) `(lam ,x ,b)) (surface b) names)]
    [(list operator a ...)
     (foldl (lambda (a f) `(app ,f ,(surface a))) (surface operator) a)]
    [_ x]))

(define (close t var-ref)
  (match t
    [(list 'Pair a b) `(Pair ,(close a var-ref) ,(close b var-ref))]
    [(list 'Pi x a b)
     (define x* (gensym x))
     `(Pi ,x* ,(close a var-ref) ,(close b (hash-set var-ref x x*)))]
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
      [(list 'Pair a b) `(Pair ,(rec a) ,(rec b))]
      [(list 'Pi y a b) `(Pi ,y ,(rec a) ,(rec b))]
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
      [(list 'app f a)
       (cond [(attempt f) => (lambda (next) `(app ,next ,a))]
             [(attempt a) => (lambda (next) `(app ,f ,next))]
             [else #f])]
      [(list 'Pair a b)
       (cond [(attempt a) => (lambda (next) `(Pair ,next ,b))]
             [(attempt b) => (lambda (next) `(Pair ,a ,next))]
             [else #f])]
      [(list 'Pi x a b)
       (cond [(attempt a) => (lambda (next) `(Pi ,x ,next ,b))]
             [(attempt b) => (lambda (next) `(Pi ,x ,a ,next))]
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
      [(list 'Pair a b) (list 'Pair (output a table) (output b table))]
      [(list 'Pi x a b)
       (define y (next-name))
       (list 'Pi (list (list y ': (output a table))) (output b (hash-set table x y)))]
      [(list 'lam x b)
       (define y (next-name))
       (list 'lambda (list y) (output b (hash-set table x y)))]
      [_ (hash-ref table t t)])))
