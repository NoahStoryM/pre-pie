#lang pre-pie
; The outer p's type mentions the outer A. The bounded syntax adapter may
; not insert that raw type below an inner binder which shadows A.
(define ((invalid [A : U] [p : (List A)]) [A : U]) : Null
  (match p [(list x) null]))
