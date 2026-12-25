#lang pre-pie
(define (grouped [w : Word] [A : Type0] [p : (List A)] [A : Type0]) : Word
 (match p [(list x) w]))
(define (immediate [w : Word] [p : (List Word)]) : Word
 ((λ ([A : Type0] [q : (List A)] [A : Type0]) : Word
    (match q [(list x) w])) Word p Null))
