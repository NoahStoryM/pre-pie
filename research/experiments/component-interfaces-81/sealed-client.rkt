#lang pre-pie
(require "api.rkt" "sealed.rkt")
(define (check-client [w : Word]) : (= Word (published-read (published-make w)) w)
  (client published w))
(define (same-public [w : Word]) : (= Word (public-roundtrip w) w) (refl Word w))
(define (proved-not-refl [w : Word]) : (= Word (published-read (published-make w)) (public-roundtrip w))
  (agree w))
(define (use-share [x : published-cell]) : (cell-api-Cell published) x)
