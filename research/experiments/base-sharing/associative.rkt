#lang pre-pie

(define-syntax-rule (with3 schema value (a b c) R body)
  (split (ann value (Record schema)) (ignored R)
    ((a rest) (split rest (ignored-again R) ((b c) body)))))

(: Assoc (Pi ([A : U] [op : (-> A A A)]) U))
(define (Assoc A op)
  (Pi ([x : A] [y : A] [z : A])
    (Id A (op (op x y) z) (op x (op y z)))))

(record Semigroup
  ([Carrier : U]
   [op : (-> Carrier Carrier Carrier)]
   [assoc : (Assoc Carrier op)]))

(: symmetric (Pi ([A : U] [x : A] [y : A]) (-> (Id A x y) (Id A y x))))
(define (symmetric A x y p)
  (J p (z q (Id A z x)) (refl A x)))

; Operations depend only on data; there is no law argument.
(: reverse-op (Pi ([A : U]) (-> (-> A A A) A A A)))
(define (reverse-op A op x y) (op y x))

; Only the new law requires the original law.
(: reverse-assoc (Pi ([A : U] [op : (-> A A A)])
                     (-> (Assoc A op) (Assoc A (reverse-op A op)))))
(define (reverse-assoc A op law x y z)
  (symmetric A (op (op z y) x) (op z (op y x)) (law z y x)))

(: opposite (-> (Record Semigroup) (Record Semigroup)))
(define (opposite s)
  (with3 Semigroup s (A op law) (Record Semigroup)
    (make-record/named Semigroup
      [Carrier A] [op (reverse-op A op)] [assoc (reverse-assoc A op law)])))

(: E U)
(define E (Pair Word Word))
(: combine (-> E E E))
(define (combine p q) (pack (car p) (cdr q)))
(: rectangular (Record Semigroup))
(define rectangular
  (make-record Semigroup E combine
    (lambda (p q r) (refl E (pack (car p) (cdr r))))))

(: reverse-rectangular (Record Semigroup))
(define reverse-rectangular (opposite rectangular))

(: normal-order
  (Pi ([x : Word] [y : Word] [u : Word] [v : Word])
    (Id E ((get Semigroup rectangular op) (pack x y) (pack u v)) (pack x v))))
(define (normal-order x y u v) (refl E (pack x v)))
(: reverse-order
  (Pi ([x : Word] [y : Word] [u : Word] [v : Word])
    (Id E ((get Semigroup reverse-rectangular op) (pack x y) (pack u v)) (pack u y))))
(define (reverse-order x y u v) (refl E (pack u y)))

(: check-reused-assoc (Assoc E (reverse-op E combine)))
(define check-reused-assoc (get Semigroup reverse-rectangular assoc))
