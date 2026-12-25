#lang pre-pie
(define (f [p : (List Word)]) : Word
 ((λ ([q : (List Word)]) : Word (match q [(list x y) x])) p))
