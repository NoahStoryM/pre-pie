#lang pre-pie
(require (rename-in "provider.rkt" [token imported] [duplicate other])
         (prefix-in again: "provider.rkt"))
(imports imported other again:token)
; Imported aliases refer to one binding; other has the same value but a distinct binding.
(: alias (Σ ([fresh : Null]) (= Null fresh fresh)))
(define alias (typed-list* Null imported (= Null again:token again:token) (refl Null imported)))
(: separate (Σ ([fresh : Null]) (= Null fresh other)))
(define separate (typed-list* Null imported (= Null imported other) (refl Null other)))
