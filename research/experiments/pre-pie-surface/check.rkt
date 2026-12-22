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
             "examples/ctp/endomorphisms.rkt" "examples/ctp/client.rkt")])
    (check-not-exn (lambda () (fixture p))))
  (check-exn #rx"negative-probe:4:[0-9]+: refl requires definitionally equal endpoints"
             (lambda () (check-text "(define-syntax-rule (forge) refl)\n(: bad (Pi ([x : Word] [y : Word]) (Id Word x y)))\n(define (bad x y) (forge))")))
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
  (check-exn #rx"refl requires definitionally equal endpoints"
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
  (check-exn #rx"refl needs an Id type"
             (lambda () (check-text "(record Nonsense ([field : refl]))")))
  (check-exn #rx"not a checked term import"
             (lambda () (check-text "(require (only-in racket/base exact-integer?))\n(imports exact-integer?)")))
  (check-exn #rx"unbound mathematical name"
             (lambda () (check-text "(: bad Word)\n(define bad (quote word))"))))
