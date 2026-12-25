#lang pre-pie
(require "nested-provider.rkt")
(define (construct [w : Word]) : Outer (outer (private-inner w) (refl Word w)))
(define (identity [x : Outer]) : Outer x)
(define empty-instance : Empty empty)
(match-define (empty) empty-instance)
(define (proof [w : Word]) : (= Word w w) (match (construct w) [(outer hidden law) (refl Word w)]))
