#lang pre-pie
(require (prefix-in k: (only-in pre-pie/base Pi lambda : match List list Word))
         "../constructions/count-macro.rkt")
(define (go [p k:: (k:List k:Word)]) k:: (k:Pi ([w k:: k:Word]) (once k:Word))
 (k:lambda (w) (k:match p [(k:list x) (exactly-once x)])))
