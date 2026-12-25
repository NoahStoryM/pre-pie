#lang pre-pie
(require (rename-in "imported-scrutinee.rkt" [sample p])
         (only-in "imported-scrutinee.rkt" [sample q])
         (prefix-in k: (only-in pre-pie/base match ann :)))
(record view ([v : Null]) #:type-name View)
(define wrong : (= Null (view-v q) (view-v q))
 (k:match (k:ann p View) k:: (= Null (view-v q) (view-v q))
   [(view x) (refl Null x)]))
