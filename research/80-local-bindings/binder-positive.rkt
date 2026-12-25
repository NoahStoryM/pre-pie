#lang pre-pie
(require (for-syntax racket/base))
;; Ann binder names can differ from lambda names; actual scopes are ordinal.
(define renamed-bare : (Π ([A : Type0] [B : Type0] [v : B]) B)
  (λ (A A v) v))
(define (typed [A : Type0] [A : Type0] [v : A]) : A v)
(define (partial [w : Word]) : Word ((typed Null) Word w))
(define (ann-different [w : Word]) : Word (renamed-bare Null Word w))
(define (typed-nearest [x : Word] [x : Null]) : Null x)
(define zero : (-> Word Null Null)
  (λ () (λ (x x) x)))
(define (domain [w : Word]) : Word
  ((λ ([x : Type0] [x : x]) : Word w) Word w))
(define (parallel [x : Word] [z : Word]) : (= Word x x)
  (let ([x z] [x x]) (refl Word x)))
(define (sequential [x : Word] [z : Word]) : (= Word z z)
  (let* ([x z] [x x]) (refl Word x)))
(define (old-annotation [T : Type0] [x : T]) : T
  (let ([T : Type0 Null] [T : Type0 Word] [q : T x]) q))
(define (sequential-type [w : Word]) : Word
  (let* ([T Word] [T T] [q : T w]) q))
(define (latest-let-list [w : Word]) : Word
  (let ([p : Word w] [p : (List Word Word) (list Word w Word w)])
    (match p [(list x y) y])))
(define (latest-let*-list [w : Word]) : Word
  (let* ([p : Word w] [p : (List Word Word) (list Word p Word w)])
    (match p [(list x y) x])))
(define-syntax-rule (keep-outer e) (λ ([x : Word] [x : Null]) : Word e))
(define-syntax-rule (repeat-name n) (λ ([n : Word] [n : Null]) : Null n))
(define (macro-capture [x : Word] [y : Word]) : (= Word x x)
  (refl Word ((keep-outer x) y null)))
(define macro-real : (-> Word Null Null) (repeat-name p))
(define (macro-real-use [w : Word]) : Null (macro-real w null))
;; An annotation macro on a repeated parameter is not expanded twice.
(define-syntax (once-domain stx)
  (syntax-case stx () [(_) (begin (displayln "SHADOW_DOMAIN_ONCE") #'Word)]))
(define (macro-domain [x : Word] [x : (once-domain)]) : Word x)

;; Exact formerly negative parallel let source under the revised ruling.
(define (same-let-original [w : Word]) : Word (let ([x w] [x w]) x))
