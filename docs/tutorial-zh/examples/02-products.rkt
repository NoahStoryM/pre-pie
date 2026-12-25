#lang pre-pie
(define (second [p : (Pair Word Word)]) : Word (cdr Word Word p))
(define (first [x : Word]) : Word
  (car Word Null (pack x null)))
(define (pair-alias [p : (Pairof Word Word)]) : (Pair Word Word) p)

(define (swap [p : (List Word Word)]) : (List Word Word)
  (match-define (list a b) p)
  (list Word b Word a))
(: swap-left (Π ([a : Word] [b : Word]) (= Word (car Word (List Word) (swap (list Word a Word b))) b)))
(define (swap-left a b) (refl Word b))

(: empty (List))
(define empty (list))
(define (empty-id [p : Null]) : (Σ () Null)
  (match p [(list) p]))
(define (heterogeneous [x : Word]) : (List (-> Word Word) Word)
  (list (-> Word Word) (lambda (w) w) Word x))
