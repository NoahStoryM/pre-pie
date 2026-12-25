#lang racket/base
(require (prefix-in pp: pre-pie/base))
(provide (rename-out [pp:set! next]) step)
(define-syntax-rule (step x e) (pp:set! x e))
