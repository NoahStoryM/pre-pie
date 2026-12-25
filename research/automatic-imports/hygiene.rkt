#lang s-exp "../../base.rkt"
(require "provider.rkt")
(define (ok [id : Word] [private : Word]) : (= Word (via-private id) id)
 (refl Word id))
