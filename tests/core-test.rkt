#lang racket/base
(require rackunit racket/runtime-path "../main.rkt" "oracle.rkt")
(define-runtime-path four "../examples/four.pp")
(define (load-string s) (read-program (open-input-string s) 'test))

(module+ test
  (define demo (read-program-file four))
  (check-equal? (program-declarations demo) '(Integer PairOf Point Twice Four))
  (check-equal? (normal-declaration demo 'Four)
                '(Sigma ((x1 : (Sigma ((x2 : Word)) Word))) (Sigma ((x3 : Word)) Word)))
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

(module+ test
  (define p (load-string ""))
  (define pkg '(Sigma ([T : U]) T))
  (define id-type '(Pi ([T : U] [w : T]) T))
  (define concrete '(ann (cons Word w) (Sigma ([T : U]) T)))
  (check-equal? (normal-expression p `(lambda (w) (car ,concrete)) '(-> Word U))
                '(lambda (x1) Word))
  (check-equal? (normal-expression p `(lambda (w) (cdr ,concrete)) '(-> Word Word))
                '(lambda (x1) x1))
  (check-true (definitionally-equal? p `(lambda (p) (cdr p))
                                    '(lambda (p) (split p (z (car z)) ((A x) x)))
                                    `(Pi ([p : ,pkg]) (car p))))
  (check-false (definitionally-equal? p '(lambda (p) p)
                                     '(lambda (p) (pack (car p) (cdr p)))
                                     `(-> ,pkg ,pkg)))
  (check-true (definitionally-equal? p '(Pair Word Word) '(Σ ([_ : Word]) Word) 'U))
  (check-true (definitionally-equal? p '(lambda (_)(Pair Word _))
                                     '(lambda (k)(Sigma ([v : Word]) k)) '(-> U U)))
  ;; Surface Pair now admits a large domain in formation, never at U.
  (check-equal? (normal-expression p '(lambda (x) (car x)) '(-> (Pair U Word) U))
                '(lambda (x1) (split x1 (x2 U) ((x3 x4) x3))))
  (define e '(lambda (T w)
               (split (ann (pack T w) (Sigma ([A : U]) A))
                      (w (car w)) ((T y) y))))
  (check-equal? (normal-expression p e id-type) '(lambda (x1) (lambda (x2) x2)))
  (define named-fixtures
    (list
     (cons '(lambda (w) (split (ann (pack Word w) (Sigma ([A : U]) A))
                               (p Word) ((x y) w))) '(-> Word Word))
     (cons '(lambda (w) (split (ann (pack w w) (Pair Word Word))
                               (p Word) ((w y) (split (ann (pack y w) (Pair Word Word))
                                                       (q Word) ((y w) y))))) '(-> Word Word))
     (cons '(lambda (p) (split p (z U) ((x y) x))) `(-> ,pkg U))
     (cons '(lambda (T w) (split (ann (pack T w) (Sigma ([A : U]) A))
                                  (p U) ((T y) (Pair T T))))
           '(Pi ([T : U] [w : T]) U))))
  (for ([fixture (in-list named-fixtures)])
    (check-equal? (normal-expression p (car fixture) (cdr fixture))
                  (oracle-normalize (car fixture) (hasheq))))
  (for ([fixture (in-list
                   (list (cons pkg 'U)
                         (cons '(Pair U Word) 'U)
                         (cons '(pack U Word) pkg)
                         (cons '(pack Word Word) pkg)
                         (cons '(pack Word Word) 'U)
                         (cons '(car (pack Word Word)) 'U)
                         (cons '(car Word) 'U)
                         (cons '(lambda (p) (split p (z U) ((a a) a))) `(-> ,pkg U))
                         (cons '(lambda (p) (split p (z a) ((a b) b))) `(-> ,pkg U))
                         (cons '(lambda (p) (split p (z U) ((a b) z))) `(-> ,pkg U))))])
    (check-exn exn:fail:pre-pie? (lambda () (normal-expression p (car fixture) (cdr fixture))))))

(module+ test
  ;; An arbitrary family can distinguish p from a freshly rebuilt pair.
  ;; Dependent split works without leaking Sigma eta into conversion.
  (define neutral-program (load-string ""))
  (define dependent
    '(Pi ([T : U] [F : (-> (Sigma ([A : U]) (-> A T)) U)]
          [k : (Pi ([A : U] [y : (-> A T)]) (F (pack A y)))]
          [p : (Sigma ([A : U]) (-> A T))])
       (F p)))
  (define direct '(lambda (T F k p) (split p (z (F z)) ((x y) (k x y)))))
  (define nested
    '(lambda (T F k p)
       (split p (z (F z))
         ((x y) (split (ann (pack x y) (Sigma ([A : U]) (-> A T)))
                  (q (F q)) ((y x) (k y x)))))))
  (check-equal? (normal-expression neutral-program direct dependent)
                (oracle-normalize direct (hasheq)))
  (check-true (definitionally-equal? neutral-program direct nested dependent))
  (check-exn exn:fail:pre-pie?
    (lambda ()
      (normal-expression neutral-program '(lambda (T F k p) (k (car p) (cdr p))) dependent))))

(define-runtime-path identity-example "../examples/identity.pp")
(module+ test
  (define identity-program (read-program-file identity-example))
  (define id-empty (load-string ""))
  (check-equal? (normal-declaration identity-program 'unit-beta) 'refl)
  (check-equal? (normal-declaration identity-program 'unit-large-beta) 'Word)
  (check-equal? (normal-declaration identity-program 'tuple3-first) '(lambda (x1) x1))
  (check-equal? (normal-declaration identity-program 'closed-neutral)
                '(J sealed (x1 x2 U) Word))
  (check-false (definitionally-equal? identity-program 'closed-neutral 'Word 'U))
  (check-true (definitionally-equal? identity-program 'Tuple0 'Null 'U))
  (check-true (definitionally-equal? identity-program 'Tuple1 '(Pair A Null) 'U))
  (check-false (definitionally-equal? identity-program 'Tuple1 'A 'U))
  (check-true (definitionally-equal? identity-program 'Tuple3
                                   '(Pair Word (Pair A (Pair Null Null))) 'U))
  (check-equal? (normal-expression identity-program
                 '(universe-transport Word refl) '(-> Word Word)) '(lambda (x1) x1))
  (check-equal? (normal-expression identity-program
                 '(lambda (w) (sym Word w w refl))
                 '(Pi ([w : Word]) (Id Word w w))) '(lambda (x1) refl))
  (check-equal? (normal-expression identity-program
                 '(lambda (w) (trans Word w w w refl refl))
                 '(Pi ([w : Word]) (Id Word w w))) '(lambda (x1) refl))
  (check-equal? (normal-expression identity-program
                 '(lambda (w) (cong Word Word (lambda (x) x) w w refl))
                 '(Pi ([w : Word]) (Id Word w w))) '(lambda (x1) refl))
  (check-equal? (normal-expression identity-program
                 '(lambda (w) (dependent-cong Word (lambda (x) (Id Word x x))
                                  (lambda (x) refl) w w refl))
                 '(Pi ([w : Word]) (Id (Id Word w w) refl refl))) '(lambda (x1) refl))
  (check-false (definitionally-equal? id-empty '(lambda (w p) p) '(lambda (w p) refl)
                '(Pi ([w : Word] [p : (Id Word w w)]) (Id Word w w))))
  (check-equal? (normal-expression id-empty 'refl '(Id U Word Word)) 'refl)
  (define proof-family-type
    '(Pi ([w : Word] [q : (Id Word w w)]) (Id (Id Word w w) q q)))
  (define proof-family
    '(lambda (w q) (J q (y p (Id (Id Word w y) p p)) refl)))
  (check-equal? (normal-expression id-empty proof-family proof-family-type)
    '(lambda (x1) (lambda (x2) (J x2 (x3 x4 (Id (Id Word x1 x3) x4 x4)) refl))))
  (define cases
    (list
     (cons proof-family proof-family-type)
     (cons 'closed-neutral 'U)
     (cons '(lambda (a b q w) (J q (a b a) w))
           '(Pi ([A : U] [B : U] [q : (Id U A B)] [w : A]) B))
     (cons '(lambda (w q) (J q (a p (Id Word ((ann (lambda (w) w) (-> Word Word)) a) a))
                                  ((ann (lambda (w) refl) (Pi ([w : Word]) (Id Word w w))) w)))
           '(Pi ([w : Word] [q : (Id Word w w)]) (Id Word w w)))
     (cons '(lambda (w q) (J ((ann (lambda (q) q) (-> (Id Word w w) (Id Word w w))) q)
                                  (w q Word) w))
           '(Pi ([w : Word] [q : (Id Word w w)]) Word))
     (cons '(lambda (w) (J (ann refl (Id Word w w)) (w p Word) w)) '(-> Word Word))
     (cons '(lambda (X q) (J q (Y p U) (Pair X Word)))
           '(Pi ([X : U] [q : (Id U X X)]) U))
     (cons '(Id ((ann (lambda (A) A) (-> U U)) (-> Word Word))
                (ann (lambda (x) x) (-> Word Word))
                (ann (lambda (x) x) (-> Word Word))) 'U)))
  (define oracle-globals (program->oracle '((define closed-neutral (J sealed (X p U) Word)))))
  (for ([fixture (in-list cases)])
    (check-equal? (normal-expression identity-program (car fixture) (cdr fixture))
                  (oracle-normalize (car fixture) oracle-globals) (format "~s" (car fixture))))
  (for ([fixture
         (in-list
          (list (cons 'refl 'Word)
                (cons '(Id U Word Word) 'U)
                (cons 'refl '(Id U U U))
                (cons '(Id refl Word Word) 'U)
                (cons '(lambda (a b) refl) '(Pi ([a : Word] [b : Word]) (Id Word a b)))
                (cons '(lambda (a b p) a) '(Pi ([a : Word] [b : Word] [p : (Id Word a b)]) (Id Word b b)))
                (cons '(lambda (a b p) refl) '(Pi ([a : Word] [b : Word] [p : (Id Word a b)]) (Id Word a b)))
                (cons '(J refl (x p U) Word) 'U)
                (cons '(J Word (x p U) Word) 'U)
                (cons '(J sealed (x x U) Word) 'U)
                (cons '(J sealed (x p U) x) 'U)
                (cons '(J sealed (x p x) Word) 'Word)
                (cons '(J sealed (x p U) U) 'U)))])
    (check-exn exn:fail:pre-pie?
      (lambda () (normal-expression identity-program (car fixture) (cdr fixture)))
      (format "~s" (car fixture)))))

(module+ test
  (define unit-defs
    (call-with-input-file identity-example
      (lambda (in)
        (program->oracle
         (let loop ()
           (define datum (read in))
           (if (eof-object? datum) '() (cons datum (loop))))))))
  ;; Exercise the independent model through both split and J.
  (for ([name '(unit-beta unit-large-beta tuple0 tuple1 tuple3)])
    (check-equal? (normal-declaration identity-program name)
                  (oracle-normalize name unit-defs)))
  (check-false (definitionally-equal? identity-program
                 '(lambda (u) u) '(lambda (u) null) '(-> Null Null))))
