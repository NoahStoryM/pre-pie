#lang racket/base
(require rackunit racket/file racket/runtime-path)
(define-runtime-path pilot ".")
(define (with-pilot f)
  (parameterize ([current-library-collection-paths
                  (cons pilot (current-library-collection-paths))])
    (f)))
(define (fixture relative)
  (with-pilot (lambda () (dynamic-require (build-path pilot relative) #f))))
(define (check-text forms)
  (with-pilot
   (lambda ()
     (define in (open-input-string (string-append "#lang pre-pie\n" forms)))
     (port-count-lines! in)
     (parameterize ([read-accept-reader #t] [current-namespace (make-base-namespace)])
       (define original (read-syntax 'negative-probe in))
       ;; Preserve all original syntax and locations. The module name is
       ;; extracted from the reader's result rather than guessed.
       (eval original)
       (dynamic-require `',(syntax-e (cadr (syntax->list original))) #f)))))
(module+ test
  (for ([p '("examples/records.rkt" "examples/modules/client.rkt" "examples/modules/macro-client.rkt"
             "examples/ctp/endomorphisms.rkt" "examples/ctp/client.rkt"
             "examples/identity/refl.rkt" "examples/identity/client.rkt")])
    (check-not-exn (lambda () (fixture p))))
  (check-exn #rx"negative-probe:.*:[0-9]+: type mismatch"
             (lambda () (check-text "(define-syntax-rule (forge x) (refl Word x))\n(: bad (Pi ([x : Word] [y : Word]) (Id Word x y)))\n(define (bad x y) (forge x))")))
  (check-exn #rx"unbound mathematical name"
             (lambda () (check-text "(: bad Word)\n(define bad hidden)")))
  (check-exn #rx"type mismatch"
             (lambda () (check-text "(: Hidden U)\n(define-opaque Hidden Word)\n(: reveal (-> Hidden Word))\n(define (reveal x) x)")))
  (check-exn #rx"type mismatch"
             (lambda () (check-text "(: A U)\n(define-opaque A Word)\n(: B U)\n(define-opaque B Word)\n(: cross (-> A B))\n(define (cross x) x)")))
  (define provider (path->string (build-path pilot "examples/modules/provider.rkt")))
  (define other (path->string (build-path pilot "examples/modules/other.rkt")))
  (check-exn #rx"type mismatch"
             (lambda ()
               (check-text (format
                            "(require (only-in (file ~s) [Hidden A]) (only-in (file ~s) [Hidden B]))\n(imports A B)\n(: cross (-> A B))\n(define (cross x) x)"
                            provider other))))
  (check-exn #rx"unbound mathematical name"
             (lambda ()
               (check-text (format
                            "(require (file ~s))\n(imports Exposed)\n(: leak Anchor)\n(define (leak x) x)"
                            provider))))
  ;; These deliberate mistakes use independently expected math outputs:
  ;; neither Hom variance nor naturality is inferred from API resemblance.
  (define ctp-src
    (file->string (build-path pilot "examples/ctp/endomorphisms.rkt")))
  (define ctp-body (substring ctp-src (add1 (string-length "#lang pre-pie"))))
  (check-exn #rx"type mismatch"
             (lambda ()
               (check-text (regexp-replace
                            #rx"[(]composeE post [(]composeE f pre[)][)]"
                            ctp-body "(composeE pre (composeE f post))"))))
  (check-exn #rx"missing, unknown, or duplicate named field"
             (lambda () (check-text "(record R ([A : U] [x : A]))\n(: r (Record R))\n(define r (make-record/named R [A Word] [A Word]))")))
  (check-exn #rx"invalid or duplicate mathematical binders"
             (lambda () (check-text "(: f (-> Word Word))\n(define (f get) get)")))
  (check-exn #rx"duplicate record template"
             (lambda () (check-text "(record R ([A : U]))\n(record R ([A : U]))")))
  (check-exn #rx"not a type|large type|type mismatch"
             (lambda () (check-text "(record Nonsense ([field : refl]))")))
  (check-exn #rx"not a checked term import"
             (lambda () (check-text "(require (only-in racket/base exact-integer?))\n(imports exact-integer?)")))
  (check-exn #rx"private proof introduction"
             (lambda () (check-text "(: p Word)\n(define p (#%refl))")))
  (check-exn #rx"expected a proper telescope"
             (lambda () (check-text "(: f (Pi (x . y) Word))\n(define f Word)")))
  (for ([bad (list "(: p (Pi ([x : Word]) (Id Word x x)))\n(define (p x) #%refl)"
                  "(provide #%refl)"
                  "(provide (rename-out [#%refl escaped]))"
                  "(define-syntax-rule (raw) #%refl)\n(: p Word)\n(define p (raw))"
                  "(: p (Id U Word Word))\n(define p (refl U Word))"
                  "(: p (Id U Word Word))\n(define p ((refl) U Word))"
                  "(: p (Pi ([x : Word]) (Id Word x x)))\n(define (p x) refl)"
                  "(: f (Pi malformed Word))\n(define f Word)"
                  "(: f (Sigma () Word))\n(define f Word)"
                  "(record R ())"
                  "(: f Word)\n(define f (lambda))"
                  "(: f Word)\n(define f (get))"
                  "(: f Word)\n(define f ())"
                  "(: f Word)\n(define (f) (f))"
                  "(: f (-> Word Word))\n(define (f x) (x x))"
                  "(: o (Pi ([x : Word]) (Id Word x x)))\n(define-opaque o (refl Word))\n(: t (Pi ([x : Word]) (Id Word (J (o x) (y h Word) x) x)))\n(define (t x) (refl Word x))")])
    (check-exn exn:fail? (lambda () (check-text bad))))
  (check-exn #rx"unbound mathematical name"
             (lambda () (check-text "(: bad Word)\n(define bad (quote word))"))))
