#lang pre-pie
(define (bad [w : Word]) : Word
 (let ([f ((λ ([T : Type0] [U : Type0]) : U w) Word)]) (f Word)))
