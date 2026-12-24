#lang pre-pie
(require (rename-in "provider.rkt" [token imported] [duplicate other])
         (prefix-in again: "provider.rkt"))
(imports imported other again:token)
(: tail-ok (Pair Null Null))
(define tail-ok (ann (cons imported again:token) (Σ ([x : Null]) Null)))
(: shadow-ok (Σ ([x : Null] [y : Null]) (= Null y y)))
(define shadow-ok (ann (cons imported (cons again:token (refl Null imported))) (Σ ([x : Null] [y : Null]) (= Null y y))))
