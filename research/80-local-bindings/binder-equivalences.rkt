#lang pre-pie
;; Each adjacent pair is expected to have identical scoped type and body.
(define bare-group : (-> Word Null Null) (λ (x x) x))
(define bare-nested : (-> Word Null Null) (λ (x) (λ (x) x)))
(define typed-group (λ ([A : Type0] [A : Type0] [x : A]) : A x))
(define typed-nested
  (λ ([A : Type0]) : (Π ([A : Type0] [x : A]) A)
    (λ ([A : Type0] [x : A]) : A x)))
(define (domain-group [w : Word] [x : Type0] [x : x]) : Word w)
(define (((domain-nested [w : Word]) [x : Type0]) [x : x]) : Word w)
(define (sigma-group [w : Word]) : (Σ ([A : Type0] [A : Type0] [x : A]) A)
  (pack Null (pack Word (pack w w))))
(define (sigma-nested [w : Word]) : (Σ ([A : Type0]) (Σ ([A : Type0]) (Σ ([x : A]) A)))
  (pack Null (pack Word (pack w w))))
(define (parallel-repeat [x : Word] [y : Word]) : Word
  (let ([x y] [x x]) x))
(define (parallel-renamed [x : Word] [y : Word]) : Word
  (let ([a y] [b x]) b))
(define (ordered-repeat [x : Word] [y : Word]) : Word
  (let* ([x y] [x x]) x))
(define (ordered-nested [x : Word] [y : Word]) : Word
  (let ([x y]) (let ([x x]) x)))
(define (shape-early [w : Word] [A : Type0] [p : (List A)] [A : Type0]) : Word
  (match p [(list x) w]))
(define ((shape-early-nested [w : Word] [A : Type0] [p : (List A)]) [A : Type0]) : Word
  (match p [(list x) w]))
(define (shape-latest [p : (List Word)] [p : (List Word Word)]) : Word
  (match p [(list x y) y]))
(define ((shape-latest-nested [p : (List Word)]) [p : (List Word Word)]) : Word
  (match p [(list x y) y]))
(define (sigma-domain-group [w : Word]) : (Σ ([x : Type0] [x : x]) Word)
  (pack Word (pack w w)))
(define (sigma-domain-nested [w : Word]) : (Σ ([x : Type0]) (Σ ([x : x]) Word))
  (pack Word (pack w w)))
(define ann-group : (Π ([A : Type0] [B : Type0] [v : B]) B)
  (λ (x x v) v))
(define ann-nested : (Π ([A : Type0] [B : Type0] [v : B]) B)
  (λ (a) (λ (b) (λ (v) v))))
