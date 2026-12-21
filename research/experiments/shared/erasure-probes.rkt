#lang racket/base
(require rackunit pre-racket pre-racket/eval
         pre-racket/private/ast pre-racket/private/structs
         (only-in pre-racket/private/check checked-module))

(define (forms ds) (map (lambda (d) (datum->syntax #f d)) ds))
(define (checked ds) (compile-pre-racket-checked (forms ds) #:tier 'base))
(define (wat ds) (compile-pre-racket (forms ds) #:tier 'base #:opt? #f))

(module+ test
  ;; A consumed owner is not an unused pure computation.
  (define dispose
    '((: demo (→ i32))
      (define (demo) (let ([e (ann (ebox) (EBox i32))]) (debox e) 7))
      (provide demo)))
  (check-equal? (eval-pre-racket-export (checked dispose) 'demo) (eval-ok '(7)))
  (check-exn #rx"unused linear binding"
    (lambda ()
      (checked '((: demo (→ i32))
                 (define (demo) (let ([e (ann (ebox) (EBox i32))]) 7))
                 (provide demo)))))
  ;; Borrowed ownership is not an owner; the release cannot move under View.
  (check-exn #rx"expected.*EBox|View"
    (lambda ()
      (checked '((: demo (→ i32))
                 (define (demo)
                   (let ([e (ann (ebox) (EBox i32))])
                     (view (e) (debox e))
                     7))
                 (provide demo)))))
  (define spin
    '((: spin (→ i32 Void))
      (define (spin n) (spin n))
      (: demo (→ i32))
      (define (demo) (begin (spin 0) 7))
      (provide demo)))
  (define seven '((: demo (→ i32)) (define (demo) 7) (provide demo)))
  (check-equal? (eval-pre-racket-export (checked spin) 'demo #:fuel 100)
                (eval-limit 'fuel))
  (check-equal? (eval-pre-racket-export (checked seven) 'demo #:fuel 100)
                (eval-ok '(7)))

  ;; Deliberate checked-IR fixture, NOT a claim this absurd value is
  ;; inhabited in verified source. The RHS is evaluated before the result.
  (define eight (expression '(const 7) #f))
  (define synthetic-trap (expression (list 'match (expression '(values ()) #f) '()) #f))
  (define body (expression (list 'let-values '() #f synthetic-trap eight) #f))
  (define (synthetic body)
    (checked-module (list (definition 'demo '() #f '(∀ () (→ () i32)) body #f))
                    (hasheq) (hasheq) (hasheq) (hasheq) (hasheq)))
  (check-equal? (eval-pre-racket-export (synthetic body) 'demo) (eval-trap 'unreachable))
  (check-equal? (eval-pre-racket-export (synthetic eight) 'demo) (eval-ok '(7)))

  ;; Numeric observations can agree even though required layout differs.
  (define (vector-payload elem)
    (list '(: run (→ i32))
          (list 'define '(run)
                (list 'let (list (list 'v (list 'ann '(empty-vector) (list 'Empty-Vectorof elem 3))))
                      '(drop-empty-vector! v) 42))
          '(provide run)))
  (check-equal? (eval-pre-racket-export (checked (vector-payload 'i32)) 'run) (eval-ok '(42)))
  (check-equal? (eval-pre-racket-export (checked (vector-payload 'Void)) 'run) (eval-ok '(42)))
  (check-true (regexp-match? #rx"call \\$free-12" (wat (vector-payload 'i32))))
  (check-false (regexp-match? #rx"call \\$free-12" (wat (vector-payload 'Void)))))
