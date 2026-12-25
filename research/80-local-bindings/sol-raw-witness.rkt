#lang racket/base
(require racket/match "../../elaborator.rkt" "../../private/core.rkt"
  (prefix-in lc: "../../private/local-check.rkt") (only-in "../../private/check.rkt" binding-body)
  (only-in "../../private/normalize.rkt" normalize call-with-budget))
(define fs (list #'(: ignored (-> Word Word))
                 #'(define ignored (lambda (x) (#%local-definitions ((p x)) x)))))
(define-values (c v) (check-source/verified fs #:budget 10000000))
(define-values (s names) (call-with-budget 10000000 (lambda () (lc:elaborate fs))))
(define body (binding-body (lc:lookup-declaration s 'ignored)))
(unless (equal? body (Lam (App (Lam (Var 1)) (Var 0))))
  (error 'witness "unexpected raw term ~s" body))
(unless (equal? (normalize body (lc:reveal-of s)) (Lam (Var 0)))
  (error 'witness "dummy did not beta erase"))
(displayln "UNUSED RHS retained in scoped Core; normalized identity exact; verified")
