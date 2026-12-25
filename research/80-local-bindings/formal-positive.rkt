#lang pre-pie
(define (outer [x : Word]) : Word x)
(define (old-function [w : Word]) : (= Word w w)
  (define (outer [x : Word]) : Word (outer x))
  (refl Word (outer w)))
(define (outer-variable [w : Word]) : Word
  (define w : Word w)
  w)
(define (nested-block [w : Word]) : Word
  (define x w)
  (let ()
    (define x x)
    x))
(define (anonymous-definitions [w : Word]) : Word
  (define _ w)
  (define _ : Type0 Word)
  w)
(define (let*-shadow [w : Word] [z : Word]) : (= Word z z)
  (let* ([x w] [x x] [x z]) (refl Word x)))
;; Distinct hygienically introduced definitions do not collide by spelling.
(define-syntax-rule (hidden v) (define scratch v))
(define (hygienic-repetition [w : Word]) : Word
  (hidden w)
  (hidden w)
  w)
(define-syntax-rule (named x v) (define x v))
(define (macro-after-signature [w : Word]) : Word
  (: q Word)
  (named q w)
  q)
(define (old-type [T : Type0] [w : T]) : T
  (define T : Type0 T)
  (define x : T w)
  x)
