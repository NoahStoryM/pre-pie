#lang racket/base
(require rackunit (for-syntax racket/base))
(module origin racket/base (define T 'internal) (provide T))
(module other racket/base (define T 'internal) (provide T))
(module facade racket/base
  (require (rename-in (submod ".." origin) [T Local]))
  (provide (rename-out [Local Public])))
(require (submod "." origin) (submod "." facade)
         (rename-in (submod "." other) [T Different])
         (for-syntax (rename-in (submod "." origin) [T CompileT])))
(define-syntax (same-origin? stx)
  (syntax-case stx () [(_ a b) (if (free-identifier=? #'a #'b) #'#t #'#f)]))
(define-syntax (phase-witness stx)
  (syntax-case stx ()
    [(_ a b)
     ;; Resolve the two IDs at their own distinct phases. The source
     ;; definition is shared; the import phases are not.
     (with-syntax ([answer (datum->syntax stx
                                (list 'quote
                                      (list (if (identifier-binding #'a 0) #t #f)
                                            (if (identifier-binding #'b 0) #t #f)
                                            (if (identifier-binding #'b 1) #t #f))))])
       #'answer)]))
(module+ test
  (check-equal? T Different)
  (check-true (same-origin? T Public))
  (check-false (same-origin? T Different))
  (check-equal? (phase-witness T CompileT) '(#t #f #t)))
