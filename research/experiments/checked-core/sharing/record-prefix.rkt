#lang racket/base
(require racket/file racket/port racket/runtime-path racket/list
         "precise.rkt" "compare.rkt" "../evidence/bridge.rkt" "../verify.rkt"
         "../../../../private/normalize.rkt"
         "../../dependent-records/surface.rkt")
(define-runtime-path base "../..")
(define (get path) (file->string (build-path base path)))
(define prior (call-with-input-string (get "ctp/category.pp") (lambda (p) (port->list read p))))
(define rs (call-with-input-string (get "dependent-records/ctp-records.pp") (lambda (p) (port->list read p))))
(define src
  (with-output-to-string
    (lambda () (for ([d (in-list (append prior (expand-records rs #:context prior)))])
                 (write d) (newline)))))
(define-values (s coarse steps) (export/evidence (source-forms (open-input-string src)) #:budget 100000000))
(define ds (precise-declarations coarse))
(define (td ds) (filter (lambda (d) (eq? (Decl-name d) 'Tdemo)) ds))
(printf "Tdemo coarse ~s precise ~s\n" (node-stats (td coarse)) (node-stats (td ds)))
(define (try n)
  (define ms (current-inexact-milliseconds))
  (define pass
    (with-handlers ([exn:fail:budget? (lambda (_) #f)])
      (verified? (recheck/evidence (take ds n) #:budget 100000000))))
  (printf "precise prefix ~a ends ~a: ~a (~a ms)\n" n (Decl-name (list-ref ds (sub1 n)))
          (if pass 'pass 'no-judgment) (- (current-inexact-milliseconds) ms)) (flush-output)
  pass)
(if (try (length ds))
    (displayln "aggregate records passed")
    (let loop ([lo 43] [hi (length ds)])
      (if (= (- hi lo) 1) (begin (try lo) (try hi))
          (let ([mid (quotient (+ lo hi) 2)]) (if (try mid) (loop mid hi) (loop lo mid))))))
