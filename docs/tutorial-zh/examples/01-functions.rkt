#lang pre-pie
(: id (Π ([A : Type0] [x : A]) A))
(define (id A x) x)
(define (id-inline [A : Type0] [x : A]) : A x)
(: word-id (-> Word Word))
(define word-id (id Word))

(define (Diagonal [A : Type0]) : Type0 (Pair A A))
(define (Twice [F : (-> Type0 Type0)] [A : Type0]) : Type0 (F (F A)))
(: Four Type0)
(define Four (Twice Diagonal Word))
(define (four [x : Word]) : Four (pack (pack x x) (pack x x)))

(: folded (Π () (-> Word Word)))
(define (folded) (word-id))
(: same (Pi ([A : Type0] [x : A]) (= A (id A x) (id-inline A x))))
(define (same A x) (refl A x))
