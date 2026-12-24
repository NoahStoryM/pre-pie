#lang s-exp "../base.rkt"
(require (rename-in "imports.rkt" [A T] [a g]))
(require (rename-in "imports.rkt" [A S] [a h]))
(imports T g h)
(: bad (List (-> T T) (-> T T)))
(define bad (typed-list* (-> T T) g (-> T T) h Null null))
