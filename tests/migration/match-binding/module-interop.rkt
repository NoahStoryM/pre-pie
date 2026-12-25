#lang pre-pie
(require (rename-in "imported-scrutinee.rkt" [sample p])
         (only-in "imported-scrutinee.rkt" [sample q])
         (prefix-in k: (only-in pre-pie/base Pi lambda : match ann List list)))
(record view ([v : Null]) #:type-name View)
(define direct : (= Null (view-v q) (view-v q))
 (k:match p [(view x) (refl Null x)]))
(define macro : (= Null (view-v q) (view-v q))
 (k:match (sample-expansion) [(view x) (refl Null x)]))
(define constant : (= Null (view-v q) (view-v q))
 (k:match (k:ann p View) k:: (= Null (view-v q) (view-v q))
   [(view x) (refl Null (view-v q))]))
(define selective : (Pair (= Null (view-v q) (view-v q))
                         (= Null (view-v other) (view-v other)))
 (k:match p
   [(view x) (pack (refl Null x) (refl Null (view-v other)))]))
(define (first [p k:: (k:List Word)]) k:: Word
 (k:match p [(k:list x) x]))
(define (dep [p k:: (k:List Word)]) k:: (= Word (first p) (first p))
 (k:match p [(k:list x) (refl Word x)]))
(define (shadow-match [match : (-> Word Word Word)] [x : Word]) : Word
 (match x x))
(define (shadow-lambda [lambda : (-> Word Word Word)] [x : Word]) : Word
 (lambda x x))
(define (shadow-ann [ann : (-> (List Word) (List Word) (List Word))]
                    [p : (List Word)] [q : (List Word)]) : Word
 (k:match (k:ann (ann p q) (k:List Word)) k:: Word [(k:list x) x]))
(record empty () #:type-name Empty)
(define zero (k:lambda () k:: Null (k:match empty [(empty) null])))
