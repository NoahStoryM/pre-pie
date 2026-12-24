#lang racket/base
(require racket/list racket/port racket/cmdline
         "../../../private/check.rkt" "../../../private/normalize.rkt")
(command-line #:args (filename)
 (define forms
   (call-with-input-file filename
     (lambda (in) (port->list (lambda (p) (read-syntax filename p)) in))))
 (define-values (sig names)
   (call-with-budget 100000000 (lambda () (elaborate forms))))
 (define pair (take-right names 2))
 (define x (lookup-declaration sig (car pair)))
 (define y (lookup-declaration sig (cadr pair)))
 (unless (and (equal? (binding-type x) (binding-type y))
              (equal? (binding-body x) (binding-body y))
              (binding-transparent? x) (binding-transparent? y))
   (error 'inline "scoped type/body difference"))
 (displayln "inline/separate annotations: exact scoped type and body equality"))
