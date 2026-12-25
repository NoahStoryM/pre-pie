#lang pre-pie
(define (direct [p : (List Word)]) : Word
 ((λ ([q : (List Word)]) : Word (match q [(list x) x])) p))
(define (explicit-ann [p : (List Word)]) : Word
 ((ann (λ (q) (match q [(list x) x]))
       (Π ([type-slot : (List Word)]) Word)) p))
(define (shadow [p : (List Word)] [w : Word]) : Word
 ((λ ([q : Word] [q : (List Word)]) : Word (match q [(list x) x])) w p))
(define (partial [w : Word]) : (-> (List Word) Word)
 ((λ ([q : Word] [q : (List Word)]) : Word (match q [(list x) x])) w))
(define (dep [A : Type0] [p : (List A)]) : A
 ((λ ([T : Type0] [q : (List T)]) : T (match q [(list x) x])) A p))
(define (typed-domain [A : Type0] [p : (List A)]) : A
 ((ann (λ (S q) (match q [(list x) x]))
       (Π ([T : Type0] [xs : (List T)]) T)) A p))
