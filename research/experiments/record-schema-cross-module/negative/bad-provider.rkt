#lang pre-pie
(provide Broken broken)
(record broken ([x : Word] [y : Word] [law : (= Word x y)]) #:type-name Broken)
(define (invalid [x : Word] [y : Word]) : Broken (broken x y (refl Word x)))
