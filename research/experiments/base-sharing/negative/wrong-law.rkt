#lang pre-pie
(: Assoc (Pi ([A : U] [op : (-> A A A)]) U))
(define (Assoc A op)
  (Pi ([x : A] [y : A] [z : A])
    (Id A (op (op x y) z) (op x (op y z)))))
(: reverse-op (Pi ([A : U]) (-> (-> A A A) A A A)))
(define (reverse-op A op x y) (op y x))
(: reverse-assoc (Pi ([A : U] [op : (-> A A A)])
                     (-> (Assoc A op) (Assoc A (reverse-op A op)))))
; Swapping endpoints requires symmetry; the original proof is not enough.
(define (reverse-assoc A op law x y z) (law z y x))
