#lang racket/base
(require racket/list racket/port racket/string racket/file "check.rkt")
(define root (current-directory))
(define (measure mode text budget)
 (define ns (make-base-namespace))
 (parameterize ([current-namespace ns])
   (define (load-module name rel imports transform)
     (define code (file->string (build-path root rel)))
     (define code* (for/fold ([s (transform code)]) ([i imports])
       (string-replace s (format "~s" (car i)) (format "'~a" (cdr i)))))
     (define newline (for/first ([c (in-string code*)] [i (in-naturals)] #:when (char=? c #\newline)) i))
     (define ds (port->list read (open-input-string (substring code* (add1 newline)))))
     (eval (list* 'module name 'racket/base ds)))
   (load-module 'mcore "private/core.rkt" '() values)
   (load-module 'mnorm "private/normalize.rkt" '(("core.rkt" . mcore))
    (lambda (s)
      (define t (string-replace s "(define (tick!)" "(provide counts)\n(define counts (make-hasheq))\n(define (tick! [kind 'unknown])\n  (hash-update! counts kind add1 0)"))
      (define t1 (string-replace t "(let recur ([t t] [cutoff cutoff])\n    (tick!)" "(let recur ([t t] [cutoff cutoff])\n    (tick! 'shift)"))
      (define t2 (string-replace t1 "(let recur ([t body] [depth 0])\n    (tick!)" "(let recur ([t body] [depth 0])\n    (tick! 'instantiate)"))
      (define t3 (string-replace t2 "(define (weak-head t reveal)\n  (tick!)" "(define (weak-head t reveal)\n  (tick! 'weak-head)"))
      (define t4 (string-replace t3 "(define (convertible? a b reveal)\n" "(define (convertible? a b reveal)\n  (hash-update! counts 'conversions add1 0)\n"))
      (define h (case mode [(zero lazy) (string-replace
        (string-replace t4 "(define (shift t amount [cutoff 0])\n  (let recur" "(define (shift t amount [cutoff 0])\n  (if (zero? amount) t\n  (let recur")
        "[_ t])))\n\n;; Replace" "[_ t]))))\n\n;; Replace")]
        [else t4]))
      (if (eq? mode 'lazy)
       (string-replace h "(equal? (normalize a reveal) (normalize b reveal))" #<<LAZY
(let same ([a a] [b b])
 (tick! 'compare)
 (or (eq? a b)
     (let ([u (weak-head a reveal)] [v (weak-head b reveal)])
       (or (eq? u v)
         (match* (u v)
          [((Var n) (Var m)) (= n m)]
          [((Global i x) (Global j y)) (and (eq? i j) (eq? x y))]
          [((Univ) (Univ)) #t] [((Word) (Word)) #t] [((Refl) (Refl)) #t]
          [((Pi a b) (Pi c d)) (and (same a c) (same b d))]
          [((Sigma a b) (Sigma c d)) (and (same a c) (same b d))]
          [((Pack a b) (Pack c d)) (and (same a c) (same b d))]
          [((Lam a) (Lam b)) (same a b)]
          [((App f a) (App g b)) (and (same f g) (same a b))]
          [((Split p m k) (Split q n l)) (and (same p q) (same m n) (same k l))]
          [((J p m k) (J q n l)) (and (same p q) (same m n) (same k l))]
          [((Id a x y) (Id b u v)) (and (same a b) (same x u) (same y v))]
          [(_ _) #f])))))
LAZY
)
       h)))
   (load-module 'mcheck "private/check.rkt" '(("core.rkt" . mcore) ("normalize.rkt" . mnorm)) values)
   (load-module 'mmain "main.rkt" '(("private/core.rkt" . mcore) ("private/check.rkt" . mcheck) ("private/normalize.rkt" . mnorm)) values)
   (define reader (dynamic-require ''mmain 'read-program))
   (define decls (dynamic-require ''mmain 'program-declarations))
   (define counts (dynamic-require ''mnorm 'counts))
   (define unknown? (dynamic-require ''mmain 'exn:fail:budget?))
   (define-values (r cpu wall gc)
    (time-apply (lambda ()
      (with-handlers ([unknown? (lambda (_) 'no-judgment)])
          (length (decls (reader (open-input-string text) #:budget budget))))) '()))
   (printf "~a result ~s cpu ~a wall ~a gc ~a counts ~s\n" mode (car r) cpu wall gc counts)
   (flush-output)))
(for ([mode '(stock zero lazy)])
 (measure mode prefix 100000000)
 (measure mode (string-append prefix bundle) 100000000))
(measure 'stock (string-append prefix bundle2) 100000000)
(measure 'stock (string-append prefix bundle2 consumer-neutral) 100000000)
(measure 'stock (string-append prefix bundle2 concrete concrete-tests) 100000000)
