#lang pre-pie
(require (prefix-in x: "reexport.rkt"))
(define (same [a : x:API] [w : Word]) : Word
 (match a [(x:assemble T m r proof) (r (m w))]))
(define (another [w : Word]) : (= Word (same x:sample w) w) (refl Word w))
(define (selected [w : Word]) : (= Word ((x:Read x:sample) ((x:Make x:sample) w)) w)
 (refl Word w))
