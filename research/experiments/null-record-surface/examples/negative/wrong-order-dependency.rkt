#lang pre-pie
; Forward dependency must not enter the telescope.
(record Bad ([x : A] [A : U]))
