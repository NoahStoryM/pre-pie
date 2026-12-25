#lang pre-pie
(define (f [w : Word]) : Word
 ((λ () (λ ([T : Type0]) : T w)) Word))
(define (g [w : Word]) : Word
 ((λ () (λ () (λ ([T : Type0]) : T w))) Word))
