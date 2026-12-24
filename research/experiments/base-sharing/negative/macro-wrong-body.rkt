#lang pre-pie
(define-syntax-rule (with3 schema value (a b c) R body)
  (split (ann value (Record schema)) (ignored R)
    ((a rest) (split rest (ignored-again R) ((b c) body)))))
(record Triple ([a : Word] [b : Word] [c : Word]))
(: bad (-> (Record Triple) (Pi ([x : Word]) Word)))
(define (bad p) (with3 Triple p (a b c) (-> Word Word) a))
