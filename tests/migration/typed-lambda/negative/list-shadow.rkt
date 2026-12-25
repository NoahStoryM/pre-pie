#lang pre-pie
; The List shape is now already compiled and keeps the outer scope.
; Thus x cannot be used as a value of the unrelated inner type A.
(define ((invalid [A : Type0] [p : (List A)]) [A : Type0]) : A
  (match p [(list x) x]))
