#lang pre-pie
(: id (Π ([A : U] [x : A]) A))
(define (id A x) x)
(define (id-inline [A : U] [x : A]) : A x)
(: word-id (-> Word Word))
(define word-id (id Word))

(define (Diagonal [A : U]) : U (Pair A A))
(define (Twice [F : (-> U U)] [A : U]) : U (F (F A)))
(: Four U)
(define Four (Twice Diagonal Word))
(define (four [x : Word]) : Four (pack (pack x x) (pack x x)))

(: folded (Π () (-> Word Word)))
(define (folded) (word-id))
(: same (Pi ([A : U] [x : A]) (= A (id A x) (id-inline A x))))
(define (same A x) (refl A x))
