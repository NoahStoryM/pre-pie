#lang pre-pie
(require "api.rkt" (prefix-in pp: pre-pie/base))
; The imported interface macro's Word is definition-site syntax, not this
; unrelated locally bound mathematical variable.
(define (shadow [Word : Type0] [s : (CellAPIType)] [w : pp:Word])
  : (= pp:Word ((cell-api-read s) ((cell-api-make s) w)) w)
  (client s w))
