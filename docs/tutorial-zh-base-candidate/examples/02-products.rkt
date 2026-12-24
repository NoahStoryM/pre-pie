#lang pre-pie
(define (second [p : (Pair Word Word)]) : Word (cdr p))
(define (first [x : Word]) : Word
  (car (ann (cons x null) (Pair Word Null))))
(define (pair-alias [p : (Pairof Word Word)]) : (Pair Word Word) p)

(define (swap [p : (List Word Word)]) : (List Word Word)
  (match-define (list a b) p)
  (list b a))
(: swap-left (Π ([a : Word] [b : Word]) (= Word (car (swap (list a b))) b)))
(define (swap-left a b) (refl Word b))

(: empty (List))
(define empty (list))
(define (empty-id [p : Null]) : (Σ () Null)
  (match p [(list) p]))
(define (heterogeneous [x : Word]) : (List (-> Word Word) Word)
  (list (lambda (w) w) x))
