#lang pre-pie
(provide Exposed Hidden select retain Marked marked marked-A marked-x marked-proof token-A token-x token-proof)
(: Anchor Type0)
(define Anchor (-> Word Word))
(: Exposed Type0)
(define Exposed Anchor)
(: Hidden Type0)
(define-opaque Hidden Anchor)
(define (select [x : Word] [y : Word]) : Word x)
(define-syntax-rule (retain result otherwise)
  ((ann (lambda (x) result) (-> Word Word)) otherwise))

(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)
(: token Marked)
(define-opaque token
  (marked (-> Word Word) (lambda (w) w)
          (refl (-> Word Word) (lambda (w) w))))
(match-define (marked token-A token-x token-proof) token)
