#lang pre-pie
(require "alias-provider.rkt" (only-in "provider.rkt" word-api))
(define (read-value [api : Copied] [w : Word]) : Word
 (match api [(copied T m r p) (r (m w))]))
(define (proof [w : Word]) : (= Word (read-value word-api w) w) (refl Word w))
