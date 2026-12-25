#lang pre-pie
(require "api.rkt" "word.rkt")
(provide seal)
(define-opaque seal : (CellAPIType) word-api)
