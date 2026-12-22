#lang pre-pie
(require (only-in "provider.rkt" Hidden) "facade.rkt")
(imports Hidden Public Exposed select)
(: use-transparency Exposed)
(define (use-transparency x) (select x x))
(: reexport-shares-type (-> Hidden Public))
(define (reexport-shares-type x) x)
