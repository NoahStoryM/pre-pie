#lang pre-pie
(define (bad [w : Word]) : Word
 ((ann ((λ ([T : Type0] [U : Type0]) : U w) Word) (Π ([U : Type0]) U)) Word))
