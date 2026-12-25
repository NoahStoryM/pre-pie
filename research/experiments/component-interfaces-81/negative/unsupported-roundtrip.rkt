#lang pre-pie
(require "../api.rkt" "../extra-law.rkt")
(define (bad [a : Word] [b : Word]) : (= (Pair Word Word) ((cell-api-make duplicate-api) ((cell-api-read duplicate-api) (pack a b))) (pack a b)) (refl (Pair Word Word) (pack a b)))
