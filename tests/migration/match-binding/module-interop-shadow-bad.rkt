#lang pre-pie
(define (bad [ann : (-> (List Word) (List Word) (List Word))]
             [p : (List Word)] [q : (List Word)]) : Word
 (match (ann p q) : Word [(list x) x]))
