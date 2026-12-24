#lang pre-pie
(require (rename-in "provider.rkt" [token imported] [duplicate other])
         (prefix-in again: "provider.rkt"))
(imports imported other again:token)
(: bad (List Null Null))
(define bad (typed-list* Null imported Null again:token Null null))
