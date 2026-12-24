#lang racket/base
(require racket/port "../private/core.rkt" "../private/evidence.rkt"
         "../private/evidence-source.rkt" "../private/scoped-evidence.rkt")
(define (read-forms p)
  (call-with-input-file p (lambda (port) (port->list (lambda (p) (read-syntax 'fixture p)) port))))
(define (snapshot path)
  (define-values (_ ds) (call-with-evidence-budget 100000000 (lambda () (elaborate/evidence (read-forms path)))))
  (define indices (for/hasheq ([d ds] [i (in-naturals)]) (values (Decl-id d) i)))
  (define (canonical t)
    (cond [(Global? t) (list 'Global (hash-ref indices (Global-id t)))]
          [(struct? t) (for/list ([part (in-vector (struct->vector t))]) (if (struct? part) (canonical part) part))]
          [else t]))
  (for/list ([d ds])
    (list (Decl-transparent? d) (canonical (Decl-type d)) (canonical (Decl-body d)))))
(define args (current-command-line-arguments))
(define a (snapshot (vector-ref args 0)))
(define b (snapshot (vector-ref args 1)))
(unless (= (length a) (length b)) (error 'compare "length"))
(for ([x a] [y b] [i (in-naturals)])
  (unless (equal? x y) (error 'compare "raw Ann-aware scoped mismatch at ~a: ~e vs ~e" i x y)))
(printf "PASS ~a raw Ann-aware scoped declarations (including opaque bodies)\n" (length a))
