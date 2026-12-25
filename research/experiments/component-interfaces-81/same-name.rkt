#lang pre-pie
(require "api.rkt" (prefix-in a: "origin-a.rkt")
         (only-in "origin-a.rkt" [seal same-seal])
         (prefix-in b: "origin-b.rkt"))
(define (alias [c : (cell-api-Cell a:seal)]) : (cell-api-Cell same-seal) c)
(define (link-a [w : Word]) : (= Word ((cell-api-read a:seal) ((cell-api-make a:seal) w)) w)
  (client a:seal w))
(define (link-b [w : Word]) : (= Word ((cell-api-read b:seal) ((cell-api-make b:seal) w)) w)
  (client b:seal w))
