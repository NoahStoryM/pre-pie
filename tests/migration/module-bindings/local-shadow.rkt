#lang pre-pie
(require (only-in pre-pie/base [Word BaseWord] [List BaseList]))
(define-opaque Word : U BaseWord)
(define (id [x : Word]) : Word x)
(define List : U Word)
(define (shadow [x : BaseWord]) : (BaseList BaseWord) (list BaseWord x))
(define (cons [x : Word]) : Word x)
