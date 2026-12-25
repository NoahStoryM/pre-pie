#lang pre-pie
(define (mk [w : Word]) : (let ([A Word]) (Σ ([B : Type0]) B))
  (pack Word w))
