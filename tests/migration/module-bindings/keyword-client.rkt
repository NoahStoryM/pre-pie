#lang pre-pie
(require "keyword-facade.rkt")
(define f (L ([x sep W]) sep W x))
(: g (P ([x sep W]) W))
(define g f)
