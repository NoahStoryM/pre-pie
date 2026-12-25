NEG={
 'constant-not-dependent':('(define (bad [p : (List Word)]) : (= Word (first p) (first p)) (match (ann p (List Word)) : (= Word (first p) (first p)) [(list x) (refl Word x)]))','type mismatch'),
 'bare-auto-binds-all':('(define (bad [p : (List Word)]) : (= Word (first p) (first p)) (match p [(list x) (refl Word (first p))]))','type mismatch'),
 'general-no-anchor':('(define (bad [w : Word]) : (= Word w w) (match (ann (list Word w) (List Word)) : (= Word w w) [(list x) (refl Word x)]))','type mismatch'),
 'nested-pattern':('(define (bad [p : (List (List Word))]) : Word (match p [(list (list x)) x]))','only irrefutable'),
 'old-motive':('(define (bad [p : (List Word)]) : Word (match p #:motive (q Word) [(list x) x]))','only one irrefutable'),
 'unused-rhs':('(define (bad [x : Word]) : Word (let ([q : Word null]) : Word x))','type mismatch'),
 'nonrec':('(define (bad [x : Word]) : Word (let ([q : Word q]) : Word x))','unbound mathematical name'),
 'abstract-lambda':('(define (bad [x : Word]) : Word ((λ ([T : U]) : T x) Word))','type mismatch'),
 'abstract-ann':('(define (bad [x : Word]) : Word ((ann (λ (T) x) (Π ([T : U]) T)) Word))','type mismatch'),
 'abstract-bare':('(define (bad [x : Word]) : Word ((λ (T) (ann x T)) Word))','lambda needs'),
 'size':('(define (bad [x : Word]) : Word (let ([T : U U]) : Word x))','U is a large type'),
 'bad-abstract-motive':('''(record marked ([A : U] [x : A]) #:type-name Marked)
 (define p : Marked (marked (-> Word Word) (λ (w) w)))
 (define result : (= (-> Word Word) (marked-x p) (marked-x p))
 (match p : (= (-> Word Word) (marked-x p) (marked-x p)) [(marked A x) (refl (-> Word Word) (marked-x p))]))''','type mismatch'),
}
NEG.update({
 'opaque-type':('(define-opaque Hidden : U Word) (define (bad [x : Word]) : Hidden (let ([A : U Hidden]) : A x))','type mismatch'),
 'opaque-function':('(define-opaque hid : (-> Word Word) (λ (x) x)) (define (bad [x : Word]) : (= Word (hid x) x) (let ([h : (-> Word Word) hid]) : (= Word (h x) x) (refl Word x)))','type mismatch'),
 'unused-large-bad':('(define (bad [x : Word]) : Word (let ([f : (-> U U) (λ (A) x)]) : Word x))','type mismatch'),
 'let-list-nonvariable':('(define (bad [x : Word]) : (Σ ([y : Word]) (= Word y y)) (let ([v : Word x]) : (Σ ([y : Word]) (= Word y y)) (list* Word (ann v Word) (= Word v v) (refl Word v))))','type mismatch'),
})
NEG['zero-abstract-type'] = ('''(define idw : (-> Word Word) (λ (w) w))
(define (second [n : Null]) : (= (-> Word Word) idw (split n (z (-> Word Word)) ((f e) f)))
 (split n (z (= (-> Word Word) idw (split z (q (-> Word Word)) ((f e) f)))) ((f e) e)))
(define (bad [q : Null]) : U (= (= (-> Word Word) idw idw) (second q) (second q)))''','type mismatch')
