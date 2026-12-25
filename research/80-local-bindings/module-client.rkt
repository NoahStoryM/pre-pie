#lang pre-pie
(require "keyword-facade.rkt")
(require (prefix-in m: (only-in pre-pie/base let let* :)))
(define (renamed [w : Word]) : Word
  (bind ([q sep Word w]) q))
(define (sequential [w : Word]) : Word
  (m:let* ([T m:: Type0 Word] [q m:: T w]) q))
(define (macro [x : Word] [y : Word]) : (= Word y y)
  (refl Word (local-macro y)))
(define (shadow [x : Word]) : Word
  (let ([let x])
    (m:let ([q let]) q)))
