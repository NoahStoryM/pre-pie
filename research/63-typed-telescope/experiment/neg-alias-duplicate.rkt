#lang s-exp "../base.rkt"
(require (rename-in "imports.rkt" [a g] [A T]))
(require (rename-in "imports.rkt" [a h] [A S]))
(imports T g h)
(: bad (List (-> T T) (-> T T)))
(define bad (typed-list (-> T T) g (-> T T) h))
