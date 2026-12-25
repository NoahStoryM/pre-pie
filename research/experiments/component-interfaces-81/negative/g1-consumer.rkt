#lang pre-pie
(require "../api.rkt" (only-in "bad-provider.rkt" good))
(define (use-good [w : Word]) : (= Word ((cell-api-read good) ((cell-api-make good) w)) w)
  (client good w))
