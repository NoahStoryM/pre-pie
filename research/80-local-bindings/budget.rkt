#lang racket/base
(require racket/list racket/match
         "../../elaborator.rkt"
         (prefix-in lc: "../../private/check.rkt")
         (only-in "../../private/source-locals.rkt" call-with-source-locals)
         (only-in "../../private/check.rkt" binding-body)
         (only-in "../../private/normalize.rkt" call-with-budget))
;; Same local scope rule, but repeated values double a syntactic function chain.
;; This is not a benchmark promise; it demonstrates the remaining cost.
(define (forms n)
  (define names (for/list ([i (in-range (add1 n))]) (string->symbol (format "f~a" i))))
  (define definitions
    (for/list ([f names] [i (in-naturals)])
      (list (list f (if (zero? i)
                        '(ann (lambda (x) x) (-> Word Word))
                        (let ([prev (list-ref names (sub1 i))])
                          `(ann (lambda (x) (,prev (,prev x))) (-> Word Word))))))))
  (define body
    (foldr (lambda (group tail) `(#%local-definitions ,group ,tail))
           (list (last names) 'w) definitions))
  (map (lambda (d) (datum->syntax #f d))
       (list '(: run (-> Word Word)) `(define (run w) ,body))))
(define (nodes t)
  (cond [(struct? t) (+ 1 (for/sum ([x (in-vector (struct->vector t) 1)]) (nodes x)))]
        [else 0]))
(for ([n '(1 4 8)])
  (define fs (forms n))
  (define-values (checked verified) (check-source/verified fs #:surface-locals? #t #:budget 100000000))
  (define-values (sig names) (call-with-budget 100000000 (lambda () (call-with-source-locals #t (lambda () (lc:elaborate fs))))))
  (printf "DEPTH ~a ERASED-CORE-NODES ~a verified\n" n (nodes (binding-body (lc:lookup-declaration sig 'run)))))
(with-handlers ([exn:fail:budget? (lambda (e) (displayln "BUDGET-0 expected no judgment"))])
  (check-source (forms 1) #:surface-locals? #t #:budget 0)
  (error 'budget "unexpected success"))
