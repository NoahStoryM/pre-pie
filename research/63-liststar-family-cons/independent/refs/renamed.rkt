#lang pre-pie
(require (rename-in "provider.rkt" [token imported] [duplicate other])
         (prefix-in again: "provider.rkt"))
(imports imported other again:token)
(: alias (Σ ([fresh : Null]) (= Null fresh fresh)))
(define alias (ann (cons imported (refl Null imported)) (Σ ([v : Null]) (= Null v v))))
(: separate (Σ ([fresh : Null]) (= Null fresh other)))
(define separate (ann (cons imported (refl Null other)) (Σ ([v : Null]) (= Null v other))))
