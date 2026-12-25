#lang pre-pie
(require "provider.rkt")
(define (wrong [w : Word]) : Wrap
  (wrap w (refl Word w)))
