#lang pre-pie
; One-object category of endomorphisms of two abstract words.
(: E Type0)
(define E (Pair Word Word))
(: EArr Type0)
(define EArr (-> E E))
(: flipE EArr)
(define (flipE p) (pack (cdr Word Word p) (car Word Word p)))
(: dupE EArr)
(define (dupE p) (pack (car Word Word p) (car Word Word p)))
(: composeE (-> EArr EArr EArr))
(define (composeE g f x) (g (f x)))
(: PointEq (-> EArr EArr Type0))
(define (PointEq f g) (Pi ([p : E]) (Id E (f p) (g p))))

(record end-category
  ([identity : EArr]
   [compose : (-> EArr EArr EArr)]
   [left-unit : (Pi ([f : EArr]) (PointEq (compose identity f) f))]
   [right-unit : (Pi ([f : EArr]) (PointEq (compose f identity) f))]
   [associate : (Pi ([h : EArr] [g : EArr] [f : EArr])
                   (PointEq (compose (compose h g) f)
                            (compose h (compose g f))))]) #:type-name EndCategory)

(: opposite-compose (-> EArr EArr EArr))
(define (opposite-compose g f) (composeE f g))
(: opposite-nontrivial (Pi ([x : Word] [y : Word])
  (Id E ((opposite-compose flipE dupE) (pack x y)) (pack y y))))
(define (opposite-nontrivial x y) (refl E (pack y y)))
(: DoubleArr Type0)
(define DoubleArr (Pair EArr EArr))
(: product-compose (-> DoubleArr DoubleArr DoubleArr))
(define (product-compose g f)
  (pack (composeE (car EArr EArr g) (car EArr EArr f))
        (composeE (cdr EArr EArr g) (cdr EArr EArr f))))
(: product-assoc (Pi ([h : DoubleArr] [g : DoubleArr] [f : DoubleArr] [x : E])
  (Pair
    (Id E ((car EArr EArr (product-compose (product-compose h g) f)) x)
          ((car EArr EArr (product-compose h (product-compose g f))) x))
    (Id E ((cdr EArr EArr (product-compose (product-compose h g) f)) x)
          ((cdr EArr EArr (product-compose h (product-compose g f))) x)))))
(define (product-assoc h g f x)
  (pack (refl E ((car EArr EArr (product-compose (product-compose h g) f)) x))
        (refl E ((cdr EArr EArr (product-compose (product-compose h g) f)) x))))
(: homE (-> EArr EArr EArr EArr))
(define (homE pre post f) (composeE post (composeE f pre)))
(: hom-calculation (Pi ([x : Word] [y : Word])
  (Id E ((homE flipE dupE dupE) (pack x y)) (pack y y))))
(define (hom-calculation x y) (refl E (pack y y)))
(: idE EArr)
(define (idE p) p)
(: end EndCategory)
(define end
  (end-category idE composeE
    (lambda (f p) (refl E (f p))) (lambda (f p) (refl E (f p))) (lambda (h g f p) (refl E (h (g (f p)))))))
(: end-op EndCategory)
(define end-op
  (end-category idE opposite-compose
    (lambda (f p) (refl E (f p))) (lambda (f p) (refl E (f p))) (lambda (h g f p) (refl E (f (g (h p)))))))

; F is identity and G conjugates by swapping the two words.
(: flip-involution (Pi ([p : E]) (Id E (flipE (flipE p)) p)))
(define (flip-involution p)
  (split p (q (Id E (flipE (flipE q)) q)) ((x y) (refl E (pack x y)))))
(: congE (Pi ([f : EArr] [x : E] [y : E])
  (-> (Id E x y) (Id E (f x) (f y)))))
(define (congE f x y p) (J p (z q (Id E (f x) (f z))) (refl E (f x))))
(: symE (Pi ([x : E] [y : E]) (-> (Id E x y) (Id E y x))))
(define (symE x y p) (J p (z q (Id E z x)) (refl E x)))
(: conjugate-arrow (-> EArr EArr))
(define (conjugate-arrow f) (composeE flipE (composeE f flipE)))
(: conjugate-id (Pi ([p : E]) (Id E ((conjugate-arrow idE) p) p)))
(define (conjugate-id p) (flip-involution p))
(: left-path (-> EArr EArr))
(define (left-path f) (composeE (conjugate-arrow f) flipE))
(: right-path (-> EArr EArr))
(define (right-path f) (composeE flipE f))
(: naturality (Pi ([f : EArr] [p : E])
  (Id E ((left-path f) p) ((right-path f) p))))
(define (naturality f p)
  (congE (lambda (q) (flipE (f q))) (flipE (flipE p)) p (flip-involution p)))
(: conjugate-comp (Pi ([g : EArr] [f : EArr] [p : E])
  (Id E ((conjugate-arrow (composeE g f)) p)
        ((composeE (conjugate-arrow g) (conjugate-arrow f)) p))))
(define (conjugate-comp g f p)
  (symE ((composeE (conjugate-arrow g) (conjugate-arrow f)) p)
        ((conjugate-arrow (composeE g f)) p)
        (naturality g (f (flipE p)))))

(record flip-record
  ([component : EArr]
   [square : (Pi ([f : EArr] [p : E])
               (Id E ((composeE (conjugate-arrow f) component) p)
                     ((composeE component f) p)))]) #:type-name FlipTransformation)
(: flip-transformation FlipTransformation)
(define flip-transformation
  (flip-record flipE naturality))
(: alpha (-> EArr EArr))
(define (alpha f)
  (composeE (conjugate-arrow f)
            (flip-record-component flip-transformation)))
(: alpha-at-identity (Pi ([p : E]) (Id E ((alpha idE) p) (flipE p))))
(define (alpha-at-identity p) (naturality idE p))
(: alpha-on-dup (Pi ([x : Word] [y : Word])
  (Id E ((alpha dupE) (pack x y)) (pack x x))))
(define (alpha-on-dup x y) (refl E (pack x x)))

(: transE (Pi ([x : E] [y : E] [z : E])
  (-> (Id E x y) (Id E y z) (Id E x z))))
(define (transE x y z p q) (J q (w r (Id E x w)) p))
(record end-setoid
  ([eq : (-> EArr EArr Type0)]
   [reflexive : (Pi ([f : EArr]) (eq f f))]
   [symmetric : (Pi ([f : EArr] [g : EArr]) (-> (eq f g) (eq g f)))]
   [transitive : (Pi ([f : EArr] [g : EArr] [h : EArr])
                   (-> (eq f g) (eq g h) (eq f h)))]) #:type-name EndSetoid)
(: pointwise EndSetoid)
(define pointwise
  (end-setoid PointEq
    (lambda (f p) (refl E (f p)))
    (lambda (f g fg p) (symE (f p) (g p) (fg p)))
    (lambda (f g h fg gh p) (transE (f p) (g p) (h p) (fg p) (gh p)))))
(: composition-congruence
  (Pi ([g : EArr] [g2 : EArr] [f : EArr] [f2 : EArr])
      (-> (PointEq g g2) (PointEq f f2)
          (PointEq (composeE g f) (composeE g2 f2)))))
(define (composition-congruence g g2 f f2 gg ff p)
  (transE (g (f p)) (g2 (f p)) (g2 (f2 p))
          (gg (f p))
          (congE g2 (f p) (f2 p) (ff p))))
(: conjugate-congruence
  (Pi ([f : EArr] [g : EArr])
      (-> (PointEq f g) (PointEq (conjugate-arrow f) (conjugate-arrow g)))))
(define (conjugate-congruence f g fg p)
  (congE flipE (f (flipE p)) (g (flipE p)) (fg (flipE p))))

(provide E EArr alpha dupE)

; The five named fields are unpacked in one source form. The adapter
; obtains the dependent result from the visible function declaration.
(: associative-from (Pi ([category : EndCategory])
  (Pi ([h : EArr] [g : EArr] [f : EArr])
    (PointEq
      ((end-category-compose category) ((end-category-compose category) h g) f)
      ((end-category-compose category) h ((end-category-compose category) g f))))))
(define (associative-from category)
  (match category
    [(end-category i c l r law) law]))
(: reverse-law-reused
  (Pi ([h : EArr] [g : EArr] [f : EArr])
      (PointEq (opposite-compose (opposite-compose h g) f)
               (opposite-compose h (opposite-compose g f)))))
(define reverse-law-reused (associative-from end-op))
