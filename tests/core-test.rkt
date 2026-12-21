#lang racket/base
(require rackunit racket/runtime-path "../main.rkt" "oracle.rkt")
(define-runtime-path four "../examples/four.pp")
(define (load-string s) (read-program (open-input-string s) 'test))

(module+ test
  (define demo (read-program-file four))
  (check-equal? (program-declarations demo) '(Integer PairOf Point Twice Four))
  (check-equal? (normal-declaration demo 'Four)
                '(Pair (Pair Word Word) (Pair Word Word)))
  (check-true (definitionally-equal? demo 'Four '(Pair Point Point) 'U))
  (check-false (definitionally-equal? demo 'Four 'Point 'U))
  (check-equal? (declaration-type demo 'PairOf) '(Pi ((x1 : U)) U))
  (check-equal? (normal-expression demo '(Pi ([y : Word]) Word) 'U)
                '(Pi ((x1 : Word)) Word))
  (check-equal? (normal-expression demo '(-> (Pi ([y : Word]) Word)) 'U)
                '(Pi ((x1 : Word)) Word))
  (define project
    (load-string
     (string-append
      "(: A U) (define-opaque A Word)"
      "(: B U) (define-opaque B Word)"
      "(: Alias U) (define Alias A)"
      "(: id (Pi ([T : U] [x : T]) T)) (define (id T x) x)"
      "(: select (Pi ([T : U] [x : T]) (Pi ([y : Word]) T)))"
      "(define (select T x) (lambda (y) x))")))
  (check-equal? (normal-declaration project 'Alias) 'A)
  (check-true (definitionally-equal? project 'Alias 'A 'U))
  (check-false (definitionally-equal? project 'A 'B 'U))
  (check-false (definitionally-equal? project 'A 'Word 'U))
  (check-equal? (normal-declaration project 'select) '(lambda (x1) (lambda (x2) (lambda (x3) x2))))
  (check-true
   (definitionally-equal? project '(lambda (w) (id Word w)) '(lambda (z) z) '(-> Word Word)))
  (check-exn exn:fail:pre-pie?
             (lambda () (normal-expression project '(lambda (w) (id A w)) '(-> Word Word))))
  (check-equal? (normal-expression project '(λ (y) y) '(Π ([x : Word]) Word))
                '(lambda (x1) x1))
  (check-true
   (definitionally-equal? project '(lambda (p) (lambda (p) p))
                         '(lambda (u) (lambda (v) v)) '(→ U U U)))
  (check-exn exn:fail:pre-pie? (lambda () (normal-expression project '(id U) '(-> U U))))
  (check-true
   (definitionally-equal? demo '(lambda (A) (lambda (B) A))
                         '(lambda (B) (lambda (A) B)) '(-> U U U)))
  (check-true
   (definitionally-equal? demo 'PairOf '(lambda (A) (PairOf A)) '(-> U U)))
  (define higher
    (load-string
     (string-append
      "(: at-word (Pi ([F : (-> U U)]) (-> (F Word) (F Word))))"
      "(define (at-word F x) x)"
      "(: witness (-> Word Word))"
      "(define (witness w) ((at-word (lambda (T) T)) w))")))
  (check-equal? (normal-declaration higher 'witness) '(lambda (x1) x1))
  (check-equal? (normal-expression higher '(at-word (lambda (T) T)) '(-> Word Word))
                '(lambda (x1) x1))
  (check-exn exn:fail:pre-pie?
             (lambda () (normal-expression higher '((lambda (T) T) Word) 'U)))
  (check-equal? (normal-expression higher '((ann (lambda (T) T) (-> U U)) Word) 'U)
                'Word)
  (define neutral (load-string "(: F (-> U U)) (define-opaque (F A) A)"))
  (check-false (definitionally-equal? neutral 'F '(lambda (A) (F A)) '(-> U U)))
  (define collision (load-string "(: x1 U) (define-opaque x1 Word)"))
  (check-equal? (normal-expression collision '(lambda (x) x1) '(-> U U))
                '(lambda (x2) x1))
  (define bad
    (list
     "(: no U) (define no U)"
     "(: no U) (define no (-> U U))"
     "(: no U) (define no (Pair Word (-> U U)))"
     "(: no U) (define no no)"
     "(: step U) (define step later) (: later U) (define later Word)"
     "(: dup U) (define dup Word) (: dup U) (define dup Word)"
     "(: evil (Pi ([x : U] [x : U]) U)) (define (evil A B) A)"
     "(: bad (-> U U U)) (define (bad a a) a)"
     "(: f (-> U U)) (define (f A) A) (: bad U) (define bad (f U))"
     "(: bad U) (define bad (Word Word))"
     "(: bad U) (define bad (lambda (x) x))"
     "(: bad U) (define-opaque bad U)"
     "(: x Word) (define x Word)"
     "(: lonely U)"
     "(: wrong U) (define different Word)"
     "(: repeat (Pi ([x : x]) U)) (define (repeat y) Word)"
     "(: f (-> U U)) (define-opaque (f X) X) (: v Word) (define v (f Word))"))
  (for ([case (in-list bad)])
    (check-exn exn:fail:pre-pie? (lambda () (load-string case)) case))
  (check-exn exn:fail:read? (lambda () (load-string "#reader racket")))
  (define read-macro-called? #f)
  (define ambient-readtable
    (make-readtable #f #\! 'terminating-macro
                    (lambda args (set! read-macro-called? #t) 'hijacked)))
  (parameterize ([current-readtable ambient-readtable])
    (define stock-program (load-string "(: ! U) (define ! Word)"))
    (check-equal? (program-declarations stock-program) '(!))
    (check-equal? (normal-declaration stock-program '!) 'Word)
    (check-false read-macro-called?))

  (check-exn exn:fail:budget?
             (lambda () (definitionally-equal? demo 'Four 'Four 'U #:budget 0)))

  ;; Differential witness families, known well-typed: nested binders repeat
  ;; names and leave arguments open under binders, at both static and value sort.
  (define corpus
    (append
     (list
      (cons 'Four 'U)
      (cons '(lambda (x) ((ann (lambda (a x) a) (-> U U U)) x Word)) '(-> U U))
      (cons '(lambda (x) ((ann (lambda (a x) x) (-> U U U)) x Word)) '(-> U U))
      (cons '(lambda (x) ((ann (lambda (a) (Pi ([x : Word]) a)) (-> U U)) x))
            '(-> U U))
      (cons '(lambda (x) ((ann (lambda (a x) a) (-> Word Word Word)) x x)) '(-> Word Word))
      (cons '(lambda (x) (lambda (x) x)) '(-> U U U)))
     (for/list ([n (in-range 14)])
       (cons (for/fold ([e 'Point]) ([i (in-range n)])
               (if (even? i) `(PairOf ,e) `((ann (lambda (y) y) (-> U U)) ,e)))
             'U))))
  (define defs
    (program->oracle
     '((define Integer Word) (define (PairOf A) (Pair A A))
       (define Point (PairOf Integer)) (define (Twice F A) (F (F A)))
       (define Four (Twice PairOf Integer)))))
  (for ([entry (in-list corpus)])
    (define term (car entry))
    (define type (cdr entry))
    (define nf (normal-expression demo term type))
    (check-equal? nf (oracle-normalize term defs) (format "~s" term))
    (check-equal? (normal-expression demo nf type) nf (format "idempotent: ~s" term))))
