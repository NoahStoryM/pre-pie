#lang racket/base
(require racket/file racket/port racket/runtime-path racket/list racket/cmdline
         "precise.rkt" "../evidence/bridge.rkt" "../verify.rkt"
         "../../../../private/normalize.rkt" "../../dependent-records/surface.rkt")
(define-runtime-path base "../..")
(define (read-datums path)
  (call-with-input-file (build-path base path) (lambda (p) (port->list read p))))
(define (record-forms)
  (define prior (read-datums "ctp/category.pp"))
  (define forms (append prior (expand-records (read-datums "dependent-records/ctp-records.pp") #:context prior)))
  (source-forms (open-input-string (with-output-to-string
     (lambda () (for ([d forms]) (write d) (newline)))))))
(define input
  (command-line #:args paths
    (cond [(null? paths) (record-forms)]
          [(null? (cdr paths)) (call-with-input-file (car paths) (lambda (p) (source-forms p (car paths))))]
          [else (error 'threshold "expected zero (record fixture) or one explicit file")])))
(define-values (s coarse steps) (export/evidence input #:budget 100000000))
(define ds (precise-declarations coarse))
(define (pass? budget)
  (with-handlers ([exn:fail:budget? (lambda (_) #f)])
    (verified? (recheck/evidence ds #:budget budget))))
(define hi 100000000)
(unless (pass? hi) (error 'threshold "no judgment at 100M; not raising budget"))
(define threshold
  (let loop ([low 0] [high hi])
    (if (= (add1 low) high) high
        (let ([mid (quotient (+ low high) 2)])
          (if (pass? mid) (loop low mid) (loop mid high))))))
(unless (and (not (pass? (sub1 threshold))) (pass? threshold))
  (error 'threshold "boundary mismatch"))
(printf "precise ~a declarations: exact minimum verifier budget ~a (one-less no judgment)\n"
        (length ds) threshold)
