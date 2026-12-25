#lang s-exp "../../base.rkt"
(require "../../tests/migration/constructions/count-macro.rkt")
(define (f [p : (List Word)]) : (-> Word Word)
 (let ([q : (List Word) p]) : (Π ([w : Word]) (once Word))
   (λ (w) (match q [(list x) (exactly-once x)]))))
