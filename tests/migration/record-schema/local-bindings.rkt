#lang pre-pie
(require (rename-in "provider.rkt" [CellAPI API] [cell-api C])
         (only-in "zero-provider.rkt" Small)
         (for-syntax racket/base))
(define (direct-zero [w : Word]) : Type0 (Small))
(define-syntax (once stx)
  (syntax-case stx ()
    [(_ x v) (begin (displayln "IMPORTED_SCHEMA_LOCAL_ONCE")
                    #'(define x : API v))]))
(define (local [w : Word]) : Word
  (once api (C Word (λ (x) x) (λ (x) x) (λ (x) (refl Word x))))
  (match api [(C T make read law) (read (make w))]))
(define (parallel [w : Word] [api : API]) : Word
  (let ([api : API word-api] [api : API api])
    (match api [(C T make read law) (read (make w))])))
(define (sequential [w : Word]) : Word
  (let* ([api : API word-api] [api : API api])
    (match api [(C T make read law) (read (make w))])))
(define (shadow [w : Word] [API : Type0] [x : API] [API : Type0]) : Word
  (match word-api [(C T make read law) (read (make w))]))
