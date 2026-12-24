#lang racket/base
(require racket/file racket/port racket/runtime-path
         "bridge.rkt" "file-check.rkt"
         "../../dependent-records/surface.rkt")
(define-runtime-path base "../..")
(define (get path) (file->string (build-path base path)))
(define (combined prefix suffix) (string-append (get prefix) "\n" (get suffix)))
(define (run desc src)
  (printf "~a: " desc) (flush-output)
  (contrast (source-forms (open-input-string src) desc) 100000000 #:prefix-rechecks? #f))
(run 'shared (combined "executable/classifier.pp" "shared/variants.pp"))
(run 'open-composition (combined "product-layout/layout.pp" "open-composition/stages.pp"))
;; Same datum expansion/assembly as dependent-records/check.rkt.
(define prior (call-with-input-string (get "ctp/category.pp") (lambda (p) (port->list read p))))
(define rs (call-with-input-string (get "dependent-records/ctp-records.pp") (lambda (p) (port->list read p))))
(define source
  (with-output-to-string
    (lambda () (for ([d (in-list (append prior (expand-records rs #:context prior)))])
                 (write d) (newline)))))
(run 'record-expanded source)
