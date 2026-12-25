#lang racket/base
(require racket/match
         "../../elaborator.rkt" "../../private/core.rkt"
         (prefix-in old: "../../private/check.rkt")
         (only-in "../../private/source-locals.rkt" call-with-source-locals)
         (only-in "../../private/normalize.rkt" call-with-budget))
(define (forms ds) (map (lambda (d) (datum->syntax #f d)) ds))
(define (must-reject thunk)
  (with-handlers ([exn:fail:pre-pie? (lambda (e) (void))])
    (thunk) (error 'boundary "unexpected success")))
;; The old raw grammar permits this ordinary name. Its spelling never
;; turns on private Base source interpretation automatically.
(define old-input
  (forms '((: #%local-definitions (-> Word Word Word))
           (define (#%local-definitions x y) x)
           (: f (-> Word Word))
           (define (f w) (#%local-definitions w w)))))
(define-values (raw checked) (check-source/verified old-input))
(define-values (sig names) (call-with-budget 1000000 (lambda () (old:elaborate old-input))))
(unless (equal? names '(#%local-definitions f)) (error 'boundary "legacy marker-like name changed"))
(must-reject (lambda () (check-source old-input #:surface-locals? #t)))
(define local-input
  (forms '((: f (-> Word Word))
           (define (f w) (#%local-definitions ((q w)) q)))))
(must-reject (lambda () (check-source local-input)))
(define-values (s v) (check-source/verified local-input #:surface-locals? #t))
(must-reject (lambda ()
  (check-source (forms '((: f (-> Word Word))
                         (define (f w) (#%local-definitions ((q U)) w))))
                #:surface-locals? #t)))
;; The mode is dynamically scoped and cannot leak to subsequent old API calls.
(define-values (raw2 checked2) (check-source/verified old-input))
(displayln "SOURCE-MODE boundary: raw old marker-like name unchanged, private form opt-in only, invalid RHS rejected, no mode leak")
