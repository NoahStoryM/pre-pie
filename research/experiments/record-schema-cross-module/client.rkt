#lang pre-pie
(require (rename-in "provider.rkt" [CellAPI API] [cell-api C]))
(define (test [api : API] [w : Word]) : (= Word ((cell-api-read api) ((cell-api-make api) w)) w)
 (cell-api-law api w))
(define (test-match [api : API] [w : Word]) : Word
 (match api [(C T make read proof) (read (make w))]))
(match-define (C Cell make read law) word-api)
(define (test-top [w : Word]) : (= Word (read (make w)) w) (law w))
