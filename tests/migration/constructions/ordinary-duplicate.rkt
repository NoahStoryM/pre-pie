#lang pre-pie
; Previous negative expectation superseded by sequential binder ruling.
(define bad (λ ([a : Word] [a : Word]) : Word a))
