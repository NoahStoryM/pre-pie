#lang racket/base
;; Verify deterministic n-1/n boundaries using the original fixture assemblies,
;; not a new checker, and never raise the historical maximum budget.
(require racket/file racket/list racket/port racket/string racket/runtime-path racket/cmdline racket/system
         (prefix-in old: "../../main.rkt")
         "../experiments/checked-core/evidence/bridge.rkt"
         "../experiments/checked-core/sharing/precise.rkt"
         "../experiments/checked-core/verify.rkt"
         "../experiments/dependent-records/surface.rkt")
(define-runtime-path exp "../experiments")
(define (get path) (file->string (build-path exp path)))
(define (datums path)
  (call-with-input-file (build-path exp path) (lambda (p) (port->list read p))))
(define (record-source)
  (define prior (datums "ctp/category.pp"))
  (with-output-to-string
    (lambda () (for ([d (append prior (expand-records (datums "dependent-records/ctp-records.pp") #:context prior))])
                 (write d) (newline)))))
(define (ctp-source)
  ;; Match #54 ctp-constructors/check.rkt exactly; no reimplementation of
  ;; source mathematics, just the same fixture concatenation.
  (string-join (list (get "ctp/category.pp")
                     (get "architecture-audit-49/path-end-category.pp")
                     (car (string-split (get "architecture-audit-49/path-category.pp") "(: Selector U)"))
                     (get "ctp-constructors/opposite.pp")
                     (get "ctp-constructors/product.pp")
                     (get "ctp-constructors/category-constructors.pp")
                     (get "ctp-constructors/product-functors.pp")
                     (get "ctp-constructors/functor-between.pp")
                     (get "ctp-constructors/two-factor.pp")) "\n"))
(define (need b msg) (unless b (error 'closeout "~a" msg)))
(define (observe thunk)
  (with-handlers ([old:exn:fail:budget? (lambda (_) 'no-judgment)])
    (thunk)))
(define (probe label src count n #:stock-boundary [stock-n #f])
  (when stock-n
    (define (at budget)
      (observe (lambda () (length (old:program-declarations
                                   (old:read-program (open-input-string src) #:budget budget))))))
    (need (eq? (at (sub1 stock-n)) 'no-judgment) "stock threshold below")
    (need (equal? (at stock-n) count) "stock threshold exact")
    (printf "PASS ~a stock ~a no-judgment / ~a pass (~a declarations)\n" label (sub1 stock-n) stock-n count)
    (flush-output))
  (define-values (sig coarse steps)
    (export/evidence (source-forms (open-input-string src) label) #:budget 100000000))
  (need (= (length coarse) count) "fixture declaration count")
  (define precise (precise-declarations coarse))
  (define (at ds budget)
    (observe (lambda () (if (verified? (recheck/evidence ds #:budget budget)) 'pass 'unexpected))))
  (need (eq? (at coarse 100000000) 'no-judgment) "coarse 100M HOLD changed")
  (printf "HOLD (expected) ~a coarse at 100000000: no-judgment\n" label) (flush-output)
  (need (eq? (at precise (sub1 n)) 'no-judgment) "precise threshold below")
  (need (eq? (at precise n) 'pass) "precise threshold exact")
  (printf "PASS ~a precise ~a no-judgment / ~a pass (~a declarations)\n" label (sub1 n) n count)
  (flush-output))
(define mode
  (command-line #:args paths
    (cond [(null? paths) 'both]
          [(equal? paths '("records")) 'records]
          [(equal? paths '("ctp")) 'ctp]
          [else (error 'closeout "expected records, ctp or no argument")])))
(unless (eq? mode 'ctp)
  (probe 'integrated-records (record-source) 53 31542480 #:stock-boundary 22063278))
(unless (eq? mode 'records)
  (probe 'ctp-54 (ctp-source) 103 41558084))
