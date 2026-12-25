#lang pre-pie
(require "simple-provider.rkt"
 (only-in "simple-provider.rkt" [Marked Renamed])
 (prefix-in p: "simple-provider.rkt")
 "zero-facade.rkt" "zero-provider.rkt")
(define (direct [p : (Marked)]) : (Marked) p)
(define (renamed [p : (Renamed)]) : (Renamed) p)
(define (prefixed [p : (p:Marked)]) : (p:Marked) p)
(define (reexported [p : (Reexported)]) : (Reexported) p)
(define small-list : (List Type0) (list Type0 (Small)))
