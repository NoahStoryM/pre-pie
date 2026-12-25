#lang pre-pie
(require "unit.rkt")
(provide pair-swap pair-swap-involutive
         pair-assoc-left pair-assoc-right pair-assoc-left-right
         pair-assoc-right-left
         pair-unit-left-intro pair-unit-left-elim
         pair-unit-left-intro-elim pair-unit-left-elim-intro
         pair-unit-right-intro pair-unit-right-elim
         pair-unit-right-intro-elim pair-unit-right-elim-intro)

; These are ordinary small-type functions. Their laws are pointwise Id
; proofs, not function extensionality or definitional eta.
(define (pair-swap [A : Type0] [B : Type0] [p : (Pair A B)]) : (Pair B A)
  (pack (cdr A B p) (car A B p)))

(define (pair-swap-involutive [A : Type0] [B : Type0] [p : (Pair A B)])
  : (= (Pair A B) (pair-swap B A (pair-swap A B p)) p)
  (split p (z (= (Pair A B) (pair-swap B A (pair-swap A B z)) z))
    ((a b) (refl (Pair A B) (pack a b)))))

; Direction is named by the resulting association.
(define (pair-assoc-left [A : Type0] [B : Type0] [C : Type0]
                         [p : (Pair A (Pair B C))])
  : (Pair (Pair A B) C)
  (pack (pack (car A (Pair B C) p) (car B C (cdr A (Pair B C) p)))
        (cdr B C (cdr A (Pair B C) p))))

(define (pair-assoc-right [A : Type0] [B : Type0] [C : Type0]
                          [p : (Pair (Pair A B) C)])
  : (Pair A (Pair B C))
  (pack (car A B (car (Pair A B) C p))
        (pack (cdr A B (car (Pair A B) C p)) (cdr (Pair A B) C p))))

(define (pair-assoc-left-right [A : Type0] [B : Type0] [C : Type0]
                               [p : (Pair A (Pair B C))])
  : (= (Pair A (Pair B C))
       (pair-assoc-right A B C (pair-assoc-left A B C p)) p)
  (split p
    (z (= (Pair A (Pair B C))
          (pair-assoc-right A B C (pair-assoc-left A B C z)) z))
    ((a bc)
     (split bc
       (z (= (Pair A (Pair B C))
             (pair-assoc-right A B C (pair-assoc-left A B C (pack a z)))
             (pack a z)))
       ((b c) (refl (Pair A (Pair B C)) (pack a (pack b c))))))))

(define (pair-assoc-right-left [A : Type0] [B : Type0] [C : Type0]
                               [p : (Pair (Pair A B) C)])
  : (= (Pair (Pair A B) C)
       (pair-assoc-left A B C (pair-assoc-right A B C p)) p)
  (split p
    (z (= (Pair (Pair A B) C)
          (pair-assoc-left A B C (pair-assoc-right A B C z)) z))
    ((ab c)
     (split ab
       (z (= (Pair (Pair A B) C)
             (pair-assoc-left A B C (pair-assoc-right A B C (pack z c)))
             (pack z c)))
       ((a b) (refl (Pair (Pair A B) C) (pack (pack a b) c)))))))

(define (pair-unit-left-intro [A : Type0] [a : A]) : (Pair Null A)
  (pack null a))
(define (pair-unit-left-elim [A : Type0] [p : (Pair Null A)]) : A
  (cdr Null A p))
(define (pair-unit-left-intro-elim [A : Type0] [a : A])
  : (= A (pair-unit-left-elim A (pair-unit-left-intro A a)) a)
  (refl A a))
(define (pair-unit-left-elim-intro [A : Type0] [p : (Pair Null A)])
  : (= (Pair Null A) (pair-unit-left-intro A (pair-unit-left-elim A p)) p)
  (split p
    (z (= (Pair Null A) (pair-unit-left-intro A (pair-unit-left-elim A z)) z))
    ((u a)
     (J (unit-contract u)
        (v h (= (Pair Null A) (pack null a) (pack v a)))
        (refl (Pair Null A) (pack null a))))))

(define (pair-unit-right-intro [A : Type0] [a : A]) : (Pair A Null)
  (pack a null))
(define (pair-unit-right-elim [A : Type0] [p : (Pair A Null)]) : A
  (car A Null p))
(define (pair-unit-right-intro-elim [A : Type0] [a : A])
  : (= A (pair-unit-right-elim A (pair-unit-right-intro A a)) a)
  (refl A a))
(define (pair-unit-right-elim-intro [A : Type0] [p : (Pair A Null)])
  : (= (Pair A Null) (pair-unit-right-intro A (pair-unit-right-elim A p)) p)
  (split p
    (z (= (Pair A Null) (pair-unit-right-intro A (pair-unit-right-elim A z)) z))
    ((a u)
     (J (unit-contract u)
        (v h (= (Pair A Null) (pack a null) (pack a v)))
        (refl (Pair A Null) (pack a null))))))
