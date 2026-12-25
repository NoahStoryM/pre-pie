#lang pre-pie
(define (f [p : (List Word)] [w : Word]) : Word
 ((λ ([q : (List Word)] [q : Word]) : Word (match q [(list x) x])) p w))
