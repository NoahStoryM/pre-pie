#lang pre-pie
(require (rename-in "provider.rkt" [token imported] [duplicate other])
         (prefix-in again: "provider.rkt"))
(imports imported other again:token)
(: tail-ok (Pair Null Null))
(define tail-ok (typed-list* Null imported Null again:token))
(: shadow-ok (Σ ([x : Null] [y : Null]) (= Null y y)))
(define shadow-ok (typed-list*/shadow Null imported Null again:token (= Null imported again:token) (refl Null imported)))
