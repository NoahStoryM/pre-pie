#lang racket/base
(require racket/list racket/port racket/string racket/file)
(define root (current-directory))
(define exps (build-path root "research/experiments"))
(define (src rel) (file->string (build-path exps rel)))
(define prefix (string-join
 (list (src "ctp/category.pp")
       (src "architecture-audit-49/path-end-category.pp")
       (car (string-split (src "architecture-audit-49/path-category.pp") "(: Selector U)"))
       (src "ctp-constructors/opposite.pp") (src "ctp-constructors/product.pp")
       (src "ctp-constructors/category-constructors.pp")
       (src "ctp-constructors/product-functors.pp")
       (src "ctp-constructors/functor-between.pp")) "\n"))
(define forms (port->list read (open-input-string prefix)))
(define sig (caddr (findf (lambda (d) (and (pair? d) (eq? (car d) ':) (eq? (cadr d) 'ProductCategory))) forms)))
(define Cat (cadr sig))
(define (show d) (format "~s\n" d))
(define type (list 'Pi (list (list 'K ': Cat) (list 'L ': Cat)) '(FunctorBetween (ProductCategory K L) K)))
(define fs1 '(O1 H1 E1 unit1 comp1 laws1))
(define fs2 '(O2 H2 E2 unit2 comp2 laws2))
(define (pack-fields fs tail) (foldr (lambda (s t) (list 'pack s t)) tail fs))
(define (split-names root fs mk-type mk-body)
 (let loop ([r root] [taken '()] [rest fs])
    (define x (car rest))
    (define y (if (= (length rest) 2) (cadr rest) (string->symbol (format "~a-rest" x))))
    (define motive (mk-type (pack-fields taken 'z)))
    (list 'split r (list 'z motive)
          (list (list x y)
                (if (= (length rest) 2) (mk-body (pack-fields (append taken (list x)) y))
                    (loop y (append taken (list x)) (cdr rest)))))))
(define (result K L) (list 'FunctorBetween (list 'ProductCategory (list 'ann K Cat) (list 'ann L Cat)) (list 'ann K Cat)))
(define body (split-names 'K fs1
 (lambda (t) (result t 'L))
 (lambda (K) (split-names 'L fs2
   (lambda (t) (result K t))
   (lambda (L) (cons 'Proj1Functor (append fs1 fs2)))))))
(define bundle (string-append (show (list ': 'BundledProj1 type)) (show (list 'define '(BundledProj1 K L) body))))
(define bundle-type
  (list 'Pi (list (list 'K ': Cat) (list 'L ': Cat))
        (list 'Sigma (list (list 'P ': Cat)) '(Pair (FunctorBetween P K) (FunctorBetween P L)))))
(define (bundle-result K L) (list 'Sigma (list (list 'P ': Cat)) (list 'Pair (list 'FunctorBetween 'P (list 'ann K Cat)) (list 'FunctorBetween 'P (list 'ann L Cat)))))
(define bundle-body
 (split-names 'K fs1 (lambda (t) (bundle-result t 'L))
    (lambda (K)
      (split-names 'L fs2 (lambda (t) (bundle-result K t))
       (lambda (L)
         (list 'pack (list 'ProductCategory (list 'ann K Cat) (list 'ann L Cat))
                     (list 'pack (cons 'Proj1Functor (append fs1 fs2)) (cons 'Proj2Functor (append fs1 fs2)))))))))
(define bundle2 (string-append (show (list ': 'ProductWithProjections bundle-type)) (show (list 'define '(ProductWithProjections K L) bundle-body))))
(define pp (build-path root "main.rkt"))
(define read-program (dynamic-require pp 'read-program))
(define program-declarations (dynamic-require pp 'program-declarations))
(define no-budget? (dynamic-require pp 'exn:fail:budget?))
(define reject? (dynamic-require pp 'exn:fail:pre-pie?))
(define (run label src expected [limit 100000000])
 (define-values (rs cpu wall gc)
  (time-apply (lambda () (with-handlers ([no-budget? (lambda (_) 'no-judgment)]
     [reject? (lambda (_) 'rejected)])
     (length (program-declarations (read-program (open-input-string src) label #:budget limit))))) '()))
 (printf "~a: ~s cpu ~a wall ~a gc ~a\n" label (car rs) cpu wall gc)
 (unless (equal? (car rs) expected) (error label "unexpected result: ~s" (car rs))))
(define package-type
  (lambda (K L)
    (list 'Sigma (list (list 'P ': Cat))
     (list 'Pair (list 'FunctorBetween 'P K) (list 'FunctorBetween 'P L)))))
(define consumer-neutral
 (string-append
  (show (list ': 'FromPackage1 (list 'Pi (list (list 'K ': Cat) (list 'L ': Cat) (list 'R ': (package-type 'K 'L))) '(FunctorBetween (car R) K))))
  (show '(define (FromPackage1 K L R) (car (cdr R))))
  (show (list ': 'FromPackage2 (list 'Pi (list (list 'K ': Cat) (list 'L ': Cat) (list 'R ': (package-type 'K 'L))) '(FunctorBetween (car R) L))))
  (show '(define (FromPackage2 K L R) (cdr (cdr R))))))
(define concrete
 (string-append (show (list ': 'ConcretePackage (package-type 'MixedExample '(PathCategory Selector))))
 (show '(define ConcretePackage (ProductWithProjections MixedExample (PathCategory Selector))))))
(define concrete-tests
 (string-append
  (show '(: FstObs (Pi ([a : Word] [b : Word]) (Id TwoWord
       ((cdr ((car (cdr (car (cdr ConcretePackage))))
               (pack LeftSelector RightSelector) (pack LeftSelector RightSelector)
               (pack FlipLoop refl))) (pack a b))
         (pack b a)))))
  (show '(define (FstObs a b) refl))
  (show '(: SndObs (Pi ([A : Selector] [B : Selector] [p : (Id Selector A B)])
         (Id (Id Selector A B)
             ((car (cdr (cdr (cdr ConcretePackage))))
              (pack LeftSelector A) (pack LeftSelector B) (pack FlipLoop p)) p))))
  (show '(define (SndObs A B p) refl))))
(define shared
#<<TEST
(: Shared (Pi ([r : (Sigma ([A : U]) (-> A A))]) (Sigma ([p : (Sigma ([A : U]) (-> A A))]) (Pi ([x : (car p)]) (Id (car p) ((cdr p) x) ((cdr p) x))))))
(define (Shared r)
 (split r (z (Sigma ([p : (Sigma ([A : U]) (-> A A))]) (Pi ([x : (car p)]) (Id (car p) ((cdr p) x) ((cdr p) x)))))
  ((A f) (pack (pack A f) (lambda (x) refl)))))
(: SharedUse (Pi ([r : (Sigma ([A : U]) (-> A A))] [x : (car (car (Shared r)))]) (Id (car (car (Shared r))) ((cdr (car (Shared r))) x) ((cdr (car (Shared r))) x))))
(define (SharedUse r x) ((cdr (Shared r)) x))
TEST
)
(define no-eta
#<<TEST
(: Eta (Pi ([r : (Sigma ([A : U]) A)]) (Id (Sigma ([A : U]) A) r (ann (pack (car r) (cdr r)) (Sigma ([A : U]) A)))))
(define (Eta r) refl)
TEST
)
(define prop-eta
  (string-replace no-eta "(define (Eta r) refl)"
    "(define (Eta r) (split r (z (Id (Sigma ([A : U]) A) z (ann (pack (car z) (cdr z)) (Sigma ([A : U]) A)))) ((A a) refl)))"))
(define wrong
 (string-append
   (show (list ': 'Wrong (list 'Pi (list (list 'K ': Cat) (list 'L ': Cat) (list 'R ': (package-type 'K 'L))) '(FunctorBetween (car R) L))))
   (show '(define (Wrong K L R) (car (cdr R))))))
(provide prefix bundle bundle2 consumer-neutral concrete concrete-tests)
(module+ main
(run 'stock-prefix prefix 100)
(run 'stock-bundled-original (string-append prefix bundle) 'no-judgment)
(run 'stock-package (string-append prefix bundle2) 101)
(run 'stock-neutral-package-consumers (string-append prefix bundle2 consumer-neutral) 103)
(run 'stock-concrete-observations (string-append prefix bundle2 concrete concrete-tests) 104)
(run 'stock-wrong-endpoint (string-append prefix bundle2 wrong) 'rejected)
(run 'stock-shared-small shared 2)
(run 'stock-no-definitional-eta no-eta 'rejected)
(run 'stock-propositional-eta prop-eta 1)
(run 'stock-large-not-U "(: Cat U) (define Cat (Sigma ([A : U]) A))" 'rejected)
)
