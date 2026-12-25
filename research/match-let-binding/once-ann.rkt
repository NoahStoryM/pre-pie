#lang s-exp "../../base.rkt"
(require "../../tests/migration/constructions/count-macro.rkt")
(define (f [w : Word]) : Word
 (match (ann (list Word w) (List (once Word))) : Word [(list x) (exactly-once x)]))
