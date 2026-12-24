#lang racket/base
(require racket/cmdline racket/port
         "../../elaborator.rkt" (only-in "../../kernel.rkt" verified?))
(define budget 1000000)
(define (forms path)
  (call-with-input-file path
    (lambda (port)
      (port-count-lines! port)
      (parameterize ([current-readtable #f] [read-accept-reader #f]
                     [read-accept-lang #f] [read-accept-compiled #f]
                     [read-accept-graph #f])
        (port->list (lambda (p) (read-syntax path p)) port)))))
(command-line #:once-each
  [("--budget") n "Separate maximum for each source/producer/verifier/comparison stage"
                (set! budget (string->number n))]
  #:args paths
  (for ([path paths])
    (define checked (check-source (forms path) #:budget budget))
    (define verified (verify-source checked #:producer-budget budget
                                            #:verification-budget budget
                                            #:comparison-budget budget))
    (unless (verified? verified) (error 'replay "independent signature not verified"))
    (printf "PASS ~a (~a declarations): frozen source + independent signature + exact scoped correspondence\n"
            path (length (source-checked-declarations checked)))))
