#lang racket/base
(require racket/match racket/port
         "../../../../private/core.rkt" "../../../../private/normalize.rkt"
         "../verify.rkt"
         (prefix-in ev: "elaborate-evidence.rkt")
         (prefix-in es: "scoped-evidence.rkt"))
(provide source-forms export/evidence recheck/evidence open/evidence)
(define (source-forms in [source 'input])
  (port-count-lines! in)
  (parameterize ([current-readtable #f] [read-accept-reader #f]
                 [read-accept-lang #f] [read-accept-compiled #f] [read-accept-graph #f])
    (let loop ([xs '()])
      (define s (read-syntax source in))
      (if (eof-object? s) (reverse xs) (loop (cons s xs))))))
(define (export/evidence forms #:budget [limit 1000000])
  (es:call-with-evidence-budget limit
    (lambda ()
      (define-values (sig ds) (ev:elaborate/evidence forms))
      (values sig ds (es:evidence-steps)))))
(define (recheck/evidence declarations #:budget [limit 1000000])
  (verify-signature declarations #:budget limit))
(define (open/evidence sig telescope term type #:budget [limit 1000000])
  (es:call-with-evidence-budget limit
    (lambda ()
      (ev:check-open (for/list ([b telescope])
                       (map (lambda (x) (datum->syntax #f x)) b))
                     (datum->syntax #f term) (datum->syntax #f type) sig))))
