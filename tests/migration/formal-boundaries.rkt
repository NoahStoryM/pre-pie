#lang racket/base
(require racket/file racket/list racket/port
         "../../elaborator.rkt" "../../kernel.rkt")
(define argv (current-command-line-arguments))
(unless (= (vector-length argv) 1) (error 'usage "pinned reference repository"))
(define root (path->complete-path (vector-ref argv 0)))
(define exp (build-path root "research/experiments"))
(define expand-records
  (dynamic-require (build-path exp "dependent-records/surface.rkt") 'expand-records))
(define (read-forms in) (port->list (lambda (p) (read-syntax 'formal-boundary p)) in))
(define (datums rel) (call-with-input-file (build-path exp rel) (lambda (p) (port->list read p))))
(define prior (datums "ctp/category.pp"))
(define records (datums "dependent-records/ctp-records.pp"))
(define record-source
  (read-forms (open-input-string (with-output-to-string
    (lambda () (for ([d (append prior (expand-records records #:context prior))]) (write d) (newline)))))))
(define paths '("ctp/category.pp" "architecture-audit-49/path-end-category.pp"
                "architecture-audit-49/path-category.pp" "ctp-constructors/opposite.pp"
                "ctp-constructors/product.pp" "ctp-constructors/category-constructors.pp"
                "ctp-constructors/product-functors.pp" "ctp-constructors/functor-between.pp"
                "ctp-constructors/two-factor.pp"))
(define (path-datums path)
  (define ds (datums path))
  (if (equal? path "architecture-audit-49/path-category.pp")
      (takef ds (lambda (d) (not (equal? d '(: Selector U)))))
      ds))
(define ctp-source
  (read-forms (open-input-string (with-output-to-string
    (lambda () (for ([d (append-map path-datums paths)]) (write d) (newline)))))))
(define (run source n wanted)
  (define handle (check-source source #:budget 100000000))
  (unless (= (length (source-checked-declarations handle)) wanted)
    (error 'boundary "incorrect fixture size"))
  (define (verifies? fuel)
    (with-handlers ([exn:fail:budget? (lambda (_) #f)])
      (verified? (verify-source handle #:producer-budget 100000000
                                #:verification-budget fuel #:comparison-budget 100000000))))
  (unless (not (verifies? (sub1 n))) (error 'boundary "one-less unexpectedly passed"))
  (unless (verifies? n) (error 'boundary "known verifier budget failed"))
  (printf "PASS formal ~a declarations; verification ~a exact, one less no judgment\n" wanted n))
(run record-source 31542480 53)
(run ctp-source 41558084 103)
