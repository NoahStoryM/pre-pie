#lang pre-pie
(require "facade.rkt" (rename-in "provider.rkt" [Public Original] [seal original-pass]))
(imports Hidden pass Original original-pass)
(: same (-> Hidden Original))
(define (same x) (pass x))
(: same-function (-> Original Hidden))
(define (same-function x) (original-pass x))
