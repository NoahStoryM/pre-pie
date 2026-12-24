#lang pre-pie
(record Structure ([A : U] [x : A]))
(: Small U)
(define Small (Record Structure))
