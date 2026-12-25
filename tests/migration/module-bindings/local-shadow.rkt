#lang pre-pie
(require (only-in pre-pie/base [Word BaseWord] [List BaseList]))
(define-opaque Word : Type0 BaseWord)
(define (id [x : Word]) : Word x)
(define List : Type0 Word)
(define (shadow [x : BaseWord]) : (BaseList BaseWord) (list BaseWord x))
(define (cons [x : Word]) : Word x)
