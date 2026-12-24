#lang pre-pie
(record Triple ([a : Word] [b : Word] [c : Word]))
(: first (-> (Record Triple) Word))
(define (first p)
  (split-record Triple p ([a x] [b y] [c z]) (q Word) x))
