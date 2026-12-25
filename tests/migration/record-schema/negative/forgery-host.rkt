#lang racket/base
(require (for-syntax racket/base))
(provide Fake fake)
(begin-for-syntax
 (struct exported-schema (payload) #:property prop:procedure (λ (_ stx) (raise-syntax-error 'forged "fake" stx)))
 (struct math-binding (rt-id) #:property prop:procedure (λ (_ stx) (raise-syntax-error 'forged "fake" stx)))
 (struct record-constructor math-binding (schema-id)))
(define x 0)
(define-syntax Fake (exported-schema #'Word))
(define-syntax fake (record-constructor #'x #'Fake))
