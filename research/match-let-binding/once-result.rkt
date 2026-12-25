#lang s-exp "../../base.rkt"
(require "../../tests/migration/constructions/count-macro.rkt")
(record cell ([value : Word]) #:type-name Cell)
(define (f [w : Word]) : Word
 (let ([p : Cell (cell w)]) : (once Word)
  (match p [(cell x) (exactly-once x)])))
