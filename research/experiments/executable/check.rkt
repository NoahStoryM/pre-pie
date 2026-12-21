#lang racket/base
(require rackunit racket/match racket/runtime-path "../../../main.rkt")
(define-runtime-path fixture "classifier.pp")
(module+ test
  (define p (read-program-file fixture))
  (define left '(lambda (x1) (lambda (x2) x1)))
  (define right '(lambda (x1) (lambda (x2) x2)))
  (for ([name '(direct-0 certified-0 projected-certified-0)])
    (check-equal? (normal-declaration p name) right))
  (for ([name '(direct-1 certified-1)])
    (check-equal? (normal-declaration p name) left))
  (for ([name '(neutral-0 neutral-1)])
    (check-true (match (normal-declaration p name)
                  [(list 'lambda _ (list 'lambda _ (list 'lambda _ (list 'split _ _ _)))) #t]
                  [_ #f])))
  (check-equal? (normal-declaration p 'cert-0)
                '(correct (lambda (x1) (lambda (x2) x1))))
  (check-true (match (normal-declaration p 'forced-0)
                [(list 'J (list 'correct _) _ _) #t] [_ #f]))
  (check-false (definitionally-equal? p 'forced-0 'tag1 'Label))
  (check-not-exn
   (lambda () (normal-expression p 'forced-correct '(Id Label forced-0 tag1))))
  (check-exn exn:fail:pre-pie?
    (lambda () (normal-expression p 'refl '(Id Label forced-0 tag1))))
  (check-exn exn:fail:pre-pie?
    (lambda () (normal-expression p 'refl '(Spec input0 tag0))))
  (check-exn exn:fail:pre-pie?
    (lambda () (normal-expression p '(lambda (T x w) (car w))
             '(Pi ([T : (-> U U)] [x : Select]) (-> (T (Answer x)) Label)))))
  (define t-params
    '([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))]
      [rec : (Pi ([A : U] [C : U]) (-> (IsProp C) (-> A C) (T A) C))]))
  (define logical-correct
    (list 'Pi t-params '(Id Label tag1 (neutral-0 T box rec))))
  (check-not-exn
   (lambda ()
     (normal-expression p
        '(lambda (T box rec)
           (from-proof-correct T rec input0 (mere T box input0)))
        logical-correct)))
  (check-exn exn:fail:pre-pie?
    (lambda () (normal-expression p '(lambda (T box rec) refl) logical-correct))))
