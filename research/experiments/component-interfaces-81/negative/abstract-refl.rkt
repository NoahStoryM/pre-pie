#lang pre-pie
(require "../api.rkt")
(define (bad [s : (CellAPIType)] [w : Word]) : (= Word ((cell-api-read s) ((cell-api-make s) w)) w) (refl Word w))
