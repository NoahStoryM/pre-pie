#lang pre-pie
(: choose (Pi ([p : (Σ ([A : U]) A)]) (car p)))
(define (choose p) (cdr p))
(: explicit (Pi ([p : (Sigma ([A : U]) A)]) (car p)))
(define (explicit p) (split p (q (car q)) ((A x) x)))
(: bundle (-> Word (Sigma ([A : U]) A)))
(define (bundle x) (pack Word x))
(: recover (-> Word Word))
(define (recover x) (choose (bundle x)))
