#lang racket/base
(require rackunit racket/match
         "../../elaborator.rkt"
         (prefix-in k: "../../kernel.rkt")
         "../../private/core.rkt" "../../private/evidence.rkt")
(define (forms xs) (map (lambda (x) (datum->syntax #f x)) xs))
(define cases
  (forms '((: alias U) (define alias Word)
           (: Seal U) (define-opaque Seal alias)
           (: id (Pi ([A : U] [x : A]) A)) (define (id A x) x)
           (: idw (-> Word Word))
           (define idw ((ann (lambda (A x) x) (Pi ([A : U] [x : A]) A)) Word))
           (: proj (-> Word Word))
           (define (proj x) (cdr (ann (cons Word x) (Sigma ([A : U]) A))))
           (: spl (-> Word Word))
           (define (spl x) (split (ann (cons Word x) (Sigma ([A : U]) A))
                                  (z (car z)) ((A w) w)))
           (: proof (Id U alias Word)) (define-opaque proof refl)
           (: neutral U) (define neutral (J proof (y p U) Word))
           (: seal-id (-> Seal Seal)) (define (seal-id x) x)
           (: shadow (Pi ([A : U] [x : A]) (-> A A)))
           (define (shadow A x) (lambda (x) x))
           (: motive-proof (Pi ([A : U] [x : A] [y : A] [p : (Id A x y)])
                               (Id (Id A x y) p p)))
           (define (motive-proof A x y p)
             (J p (z q (Id (Id A x z) q q)) refl)))))
(module+ test
  (define c (check-source cases #:budget 10000000))
  (check-true (source-checked? c))
  (check-false (k:verified? c))
  (check-equal? (source-checked-declarations c)
                '(alias Seal id idw proj spl proof neutral seal-id shadow motive-proof))
  (define v (verify-source c #:producer-budget 10000000 #:verification-budget 10000000))
  (check-true (k:verified? v))
  (check-false (source-checked? v))
  (check-exn exn:fail:contract? (lambda () (verify-source cases)))
  (check-exn exn:fail:contract? (lambda () (verify-source v)))
  (define-values (source again) (check-source/verified cases #:budget 10000000))
  (check-true (source-checked? source))
  (check-true (k:verified? again))
  (check-equal? (source-checked-declarations source) (source-checked-declarations c))
  (for ([bad
         (list '((: x U) (define x U))
               '((: bad U) (define bad (ann Word Word)))
               '((: x U) (define-opaque x x))
               '((: A U) (define-opaque A Word) (: p (Id U A Word)) (define p refl))
               '((: f (Pi ([A : U] [x : A] [y : A] [p : (Id A x y)]) (Id A x y)))
                 (define (f A x y p) refl)))])
    (check-exn exn:fail:pre-pie? (lambda () (check-source (forms bad)))))
  ;; Distinct exhaustion paths. An already accepted source can fail an
  ;; optional verification budget; the source property does not change.
  (check-exn exn:fail:budget? (lambda () (check-source cases #:budget 0)))
  (check-exn exn:fail:evidence-budget?
             (lambda () (verify-source c #:producer-budget 0)))
  (check-exn k:exn:fail:budget?
             (lambda () (verify-source c #:producer-budget 10000000 #:verification-budget 0)))
  (check-exn exn:fail:budget?
             (lambda () (verify-source c #:producer-budget 10000000
                                         #:verification-budget 10000000 #:comparison-budget 0)))
  (check-true (k:verified? (verify-source c #:producer-budget 10000000
                                           #:verification-budget 10000000)))
  ;; Direct verification entry accepts raw witness data, not a source
  ;; elaborator success flag. Ordinary core shapes only.
  (define a (gensym 'Same)) (define b (gensym 'Same))
  (define sig (k:verify-signature (list (Decl a 'Same (Univ) (Word) #f)
                                      (Decl b 'Same (Univ) (Word) #f))))
  (define A (Global a 'Same)) (define B (Global b 'Same))
  (check-true (k:verified? sig))
  (check-exn k:exn:fail:core? (lambda () (k:verify-term sig (Refl) (Id (Univ) A B))))
  (check-exn k:exn:fail:core? (lambda () (k:verify-term sig (Refl) (Id (Univ) A (Word)))))
  (define sealed (k:verify-term sig A (Univ)))
  (check-equal? (k:checked-term-normal-form sealed) A)
  (define open (k:verify-term sig (Var 0) (Var 1) #:context (list (Univ) (Var 0))))
  (check-true (k:checked-term? open))
  (check-equal? (k:checked-term-term open) (Var 0))
  (define empty (k:verify-signature '()))
  (define witness (Ann (Lam (Lam (Var 0))) (Pi (Univ) (Pi (Var 0) (Var 1)))))
  (define exact (k:verify-term empty (App witness (Word)) (Pi (Word) (Word))))
  (check-equal? (k:checked-term-term exact) (App (Lam (Lam (Var 0))) (Word)))
  (check-exn k:exn:fail:core?
             (lambda () (k:verify-term empty (App (Lam (Lam (Var 0))) (Word)) (Pi (Word) (Word)))))
  ;; Refl in a dependent type used by a later lambda. No new synthesis rule.
  (define refl-forms
    (forms '((: id-at-path (Pi ([p : (Id U Word Word)])
                              (-> (-> (J p (y q U) Word) (J p (y q U) Word))
                                  (-> (J p (y q U) Word) (J p (y q U) Word)))))
             (define (id-at-path p f) f)
             (: id-word (-> Word Word))
             (define id-word (id-at-path refl (lambda (x) x))))))
  (check-true (k:verified? (verify-source (check-source refl-forms)))))
