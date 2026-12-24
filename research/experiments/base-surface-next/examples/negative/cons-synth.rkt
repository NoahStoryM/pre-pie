#lang pre-pie
(define (wrong [x : Word]) : Word (car (cons x null)))
