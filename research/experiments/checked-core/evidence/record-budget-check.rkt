#lang racket/base
(require racket/file racket/port racket/runtime-path racket/list
         "bridge.rkt" "../verify.rkt"
         "../../../../private/normalize.rkt"
         (prefix-in stock: "../../../../main.rkt")
         "../../dependent-records/surface.rkt")
(define-runtime-path base "../..")
(define (get path) (file->string (build-path base path)))
(define prior (call-with-input-string (get "ctp/category.pp") (lambda (p) (port->list read p))))
(define rs (call-with-input-string (get "dependent-records/ctp-records.pp") (lambda (p) (port->list read p))))
(define source
  (with-output-to-string
    (lambda () (for ([d (in-list (append prior (expand-records rs #:context prior)))])
                 (write d) (newline)))))
;; Reconfirm the stock threshold already used by normalization-baseline.
(define (stock-at n)
  (with-handlers ([stock:exn:fail:budget? (lambda (_) 'no-judgment)])
    (length (stock:program-declarations
             (stock:read-program (open-input-string source) #:budget n)))))
(define one-less (stock-at 22063277))
(define exact (stock-at 22063278))
(printf "stock 22063277: ~a; stock 22063278: ~a\n" one-less exact)
(unless (and (eq? one-less 'no-judgment) (equal? exact 53))
  (error 'record-budget-check "stock threshold changed"))
(define-values (s ds steps) (export/evidence (source-forms (open-input-string source)) #:budget 100000000))
(printf "exporter passed ~a declarations, traversal ~a\n" (length ds) steps)
(define (try n)
  (define ms (current-inexact-milliseconds))
  (define pass
    (with-handlers ([exn:fail:budget? (lambda (_) #f)])
      (verified? (recheck/evidence (take ds n) #:budget 100000000))))
  (printf "prefix ~a ends ~a: ~a (~a ms)\n" n (Decl-name (list-ref ds (sub1 n)))
          (if pass 'pass 'no-judgment) (- (current-inexact-milliseconds) ms)) (flush-output)
  pass)
;; Full prefix 53 was independently observed exhausted; 43 previously passed.
;; Search the monotone cumulative-budget boundary, confirming both endpoints.
(let loop ([lo 43] [hi (length ds)])
  (if (= (- hi lo) 1)
      (begin (try lo) (try hi))
      (let ([mid (quotient (+ lo hi) 2)]) (if (try mid) (loop mid hi) (loop lo mid)))))
