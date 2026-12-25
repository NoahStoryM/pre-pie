#lang racket/base
(require (prefix-in pp: pre-pie/base) "provider.rkt")
(provide (rename-out [Marked API] [marked assemble] [pp:set! next]) sealed advance)
(define-syntax-rule (advance x e) (pp:set! x e))
