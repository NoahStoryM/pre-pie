#lang pre-pie
(record Triple ([x : Word] [y : Word] [z : Word]))
(: first (-> (Record Triple) Word))
(define (first p) (split-record Triple p ([x x] [y y] [z z]) (q Word) x))
