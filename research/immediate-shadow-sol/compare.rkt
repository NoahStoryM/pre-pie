#lang racket/base
(require racket/port "../../elaborator.rkt" "../../private/core.rkt"
  (prefix-in lc: "../../private/local-check.rkt")
  (only-in "../../private/check.rkt" binding-type binding-body)
  (only-in "../../private/normalize.rkt" call-with-budget normalize))
(define p (vector-ref (current-command-line-arguments) 0))
(define fs (call-with-input-file p (λ (i) (port->list (λ (x) (read-syntax p x)) i))))
(define-values (checked verified) (check-source/verified fs #:budget 10000000))
(define-values (sig names) (call-with-budget 10000000 (λ () (lc:elaborate fs))))
(define (entry n) (lc:lookup-declaration sig n))
(define first (entry 'pp_serial_3))
(for ([n '(pp_serial_10 pp_serial_17)])
 (define b (entry n))
 (unless (and (equal? (binding-type first) (binding-type b)) (equal? (binding-body first) (binding-body b)))
   (error 'scoped "shadow form differs ~a ~s ~s" n (binding-body first) (binding-body b))))
(unless (equal? (normalize (binding-body first) (lc:reveal-of sig)) (Lam (Lam (Var 1))))
  (error 'scoped "wrong beta normalization"))
(displayln (binding-body first))
(displayln "EXACT grouped shadow lambda application / nested contiguous lambda application / parallel let")
; Further exact compare previously rejected full/grouped typed direct call.
(define names0
 (for/list ([x fs] #:when (let ([l (syntax->list x)]) (and l (eq? (syntax-e (car l)) ':)))) (syntax-e (cadr (syntax->list x)))))
; Inspect from serial trace indices to avoid relying on printed binder names.
(define group (entry (list-ref names0 15)))
(define spine (entry (list-ref names0 16)))
(displayln names0)
(unless (and (equal? (binding-type group) (binding-type spine)) (equal? (binding-body group) (binding-body spine)))
  (error 'scoped "typed contiguous spine differs"))
(displayln "EXACT full typed group vs newly flattened typed application spine")
