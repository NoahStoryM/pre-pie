#lang s-exp "../../base.rkt"
(require "../../tests/migration/constructions/count-macro.rkt")
(define (f [w : Word]) : Word
 (let ([p : (List (once Word)) (list Word w)]) : Word
  (match p : Word [(list x) (exactly-once x)])))
