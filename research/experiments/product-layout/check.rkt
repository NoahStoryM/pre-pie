#lang racket/base
(require rackunit racket/runtime-path racket/file "../../../main.rkt" "lower.rkt")
(define-runtime-path fixture "layout.pp")
(define left '(Pair Word (Pair Word Word)))
(define right '(Pair (Pair Word Word) Word))
(define n-left '(Pair (Pair Word (Pair Null Word)) Word))
(define n-right '(Pair Word (Pair (Pair Null Word) Word)))
(define (tuple path entry a b ref cert)
  (call-with-values (lambda () (compile-export path entry a b ref cert)) list))
(define (unsupported? e)
  (and (exn:fail? e) (regexp-match? #rx"^compile-export: unsupported " (exn-message e))))

(module+ test
  (define p (read-program-file fixture))
  (for ([item (in-list
               (list (list 'swap left right '(3 3 (1 2 0)))
                     (list 'associate n-left n-right '(3 3 (0 1 2)))
                     (list 'left-unit '(Pair Null Word) 'Word '(1 1 (0)))
                     (list 'right-unit '(Pair Word Null) 'Word '(1 1 (0)))
                     (list 'left-intro 'Word '(Pair Null Word) '(1 1 (0)))
                     (list 'right-intro 'Word '(Pair Word Null) '(1 1 (0)))
                     (list 'unit-only 'Null 'Null '(0 0 ()))
                     (list 'mutated left right '(3 3 (2 1 0)))) )])
    (define entry (car item))
    (check-equal? (tuple fixture entry (cadr item) (caddr item)
                         (string->symbol (format "~a-spec" entry))
                         (string->symbol (format "~a-correct" entry)))
                  (cadddr item)))
  (check-false (definitionally-equal? p left right 'U))
  (check-false (definitionally-equal? p 'Null '(Pair Null Null) 'U))
  (check-false (definitionally-equal? p 'Word '(Pair Null Word) 'U))
  (check-false (definitionally-equal? p 'swap 'swap-spec (list '-> left right)))
  (check-not-exn (lambda ()
     (normal-expression p 'swap-roundtrip
                        (list 'Pi (list (list 'p ': left))
                              (list 'Id left '(unswap (swap p)) 'p)))))
  (check-exn exn:fail:pre-pie?
    (lambda () (tuple fixture 'mutated left right 'swap-spec 'swap-correct)))
  (check-exn exn:fail:pre-pie?
    (lambda () (tuple fixture 'swap left left 'swap-spec 'swap-correct)))
  (check-exn unsupported?
    (lambda () (tuple fixture 'opaque-unit 'Null 'Null 'opaque-unit 'opaque-unit-correct)))
  (check-exn unsupported?
    (lambda () (tuple fixture 'forced-unit 'Null 'Null 'forced-unit 'forced-unit-correct)))

  ;; Typed negative with a zero-width subtree beside a retained Word.
  (define blocked (make-temporary-file "blocked-layout-~a.pp"))
  (dynamic-wind
    void
    (lambda ()
      (call-with-output-file blocked #:exists 'truncate/replace
        (lambda (port)
          (display (file->string fixture) port)
          (display
           "\n(: blocked-pair (-> Word (Pair Word Null)))\n(define (blocked-pair a) (pack a (forced-unit null)))\n(: blocked-pair-ok (Pi ([a : Word]) (Id (Pair Word Null) (blocked-pair a) (blocked-pair a))))\n(define (blocked-pair-ok a) refl)\n"
           port)))
      (check-not-exn (lambda () (read-program-file blocked)))
      (check-exn unsupported?
        (lambda () (tuple blocked 'blocked-pair 'Word '(Pair Word Null)
                          'blocked-pair 'blocked-pair-ok))))
    (lambda () (delete-file blocked))))
