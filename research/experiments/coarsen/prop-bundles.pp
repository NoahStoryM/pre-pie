; Proposition codes are packaged in a large type, not themselves in U.
(: IsProp (-> U U))
(define (IsProp A) (Pi ([x : A] [y : A]) (Id A x y)))

(: bundle (Pi ([A : U]) (-> (IsProp A) (Sigma ([T : U]) (IsProp T)))))
(define (bundle A h) (pack A h))

(: carry (-> (Sigma ([T : U]) (IsProp T)) U))
(define (carry p) (car p))
(: certificate (Pi ([p : (Sigma ([T : U]) (IsProp T))]) (IsProp (carry p))))
(define (certificate p) (cdr p))

(: constant-predicate
   (Pi ([X : U] [A : U]) (-> (IsProp A) X (Sigma ([T : U]) (IsProp T)))))
(define (constant-predicate X A h x) (bundle A h))
