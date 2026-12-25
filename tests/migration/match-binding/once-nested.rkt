#lang pre-pie
(require "../constructions/count-macro.rkt")
(define (f [p : (List Word)]) : (Π ([w : Word]) (once Word))
 (λ (w) (match p [(list x) (exactly-once x)])))
