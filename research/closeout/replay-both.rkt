#lang racket/base
;; Adapter for the legacy #59 runner, which expects the #55 success marker.
;; Keep prior runner unchanged; fail unless both actual independent checks pass.
(require racket/runtime-path racket/system)
(define-runtime-path exp "../experiments")
(define racket-exe (or (find-executable-path (or (getenv "RACKET") "racket")) (error 'replay "racket not found")))
(define args (vector->list (current-command-line-arguments)))
(for ([p '("checked-core/evidence/file-check.rkt" "checked-core/sharing/compare.rkt")])
  (define result (apply system*/exit-code racket-exe (path->string (build-path exp p)) args))
  (unless (zero? result) (exit result)))
