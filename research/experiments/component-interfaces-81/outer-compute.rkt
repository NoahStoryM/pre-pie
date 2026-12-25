#lang pre-pie
(require "api.rkt" "word.rkt")
; The derived component stays transparent even when its imported dependency
; is opaque. Projection/Pair rules still reduce the transparent outer layer.
(define (outer [w : Word]) : (Pair Word Null)
  (pack ((reader-api-get (derive word-sealed)) w) null))
(define (same-neutral [w : Word])
  : (= Word (car Word Null (outer w)) ((cell-api-read word-sealed) ((cell-api-make word-sealed) w)))
  (refl Word ((cell-api-read word-sealed) ((cell-api-make word-sealed) w))))
