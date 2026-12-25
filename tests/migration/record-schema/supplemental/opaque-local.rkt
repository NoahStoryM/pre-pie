#lang pre-pie
(require "provider.rkt")
(define (same [p : Wrap]) : Wrap p)
(define (rebuild [p : Wrap]) : Wrap
  (match p [(wrap x proof) (wrap x proof)]))
(define (internal [p : Wrap]) : Wrap
  (define q : Wrap p)
  (match-define (wrap x proof) q)
  (wrap x proof))
