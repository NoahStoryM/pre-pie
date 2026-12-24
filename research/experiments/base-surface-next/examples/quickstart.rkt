#lang pre-pie
(record marked
  ([A : U] [x : A] [proof : (= A x x)])
  #:type-name Marked)

(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))

(define (example [w : Word]) : (= Word w w)
  (certificate (marked Word w (refl Word w))))

(define (swap [p : (List Word Word)]) : (List Word Word)
  (match-define (list a b) p)
  (list b a))
