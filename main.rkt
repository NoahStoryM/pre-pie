#lang racket/base
(require racket/cmdline racket/port
         "private/core.rkt" "private/check.rkt" "private/normalize.rkt")
(provide read-program read-program-file program-declarations
         declaration-type normal-declaration normal-expression definitionally-equal?
         (struct-out exn:fail:pre-pie) (struct-out exn:fail:budget))

;; Export no constructors for a program or checked core. Library queries accept
;; untrusted syntax/datum and check it again; driver files are not Racket modules.
(struct program (signature names))
(define default-budget 1000000)
(define (with-limit limit run)
  (unless (exact-nonnegative-integer? limit)
    (raise-argument-error 'pre-pie "exact-nonnegative-integer?" limit))
  (call-with-budget limit run))
(define (read-program input [source 'input] #:budget [limit default-budget])
  (port-count-lines! input)
  (define forms
    ;; A library caller's readtable can run arbitrary Racket code on an
    ;; input character. Read with the stock table and disallow reader modules.
    (parameterize ([current-readtable #f]
                   [read-accept-reader #f]
                   [read-accept-lang #f]
                   [read-accept-compiled #f]
                   [read-accept-graph #f])
      (let loop ([items '()])
        (define next (read-syntax source input))
        (if (eof-object? next) (reverse items) (loop (cons next items))))))
  (with-limit limit
    (lambda ()
      (define-values (sig names) (elaborate forms))
      (program sig names))))
(define (read-program-file path #:budget [limit default-budget])
  (call-with-input-file path
    (lambda (in) (read-program in path #:budget limit))))
(define (program-declarations p) (program-names p))
(define (get-binding who p name)
  (or (lookup-declaration (program-signature p) name)
      (raise-arguments-error who "unknown declaration" "name" name)))
(define (declaration-type p name #:budget [limit default-budget])
  (define entry (get-binding 'declaration-type p name))
  (with-limit limit (lambda () (core->datum (normalize (binding-type entry)
                                                      (reveal-of (program-signature p)))))))
(define (normal-declaration p name #:budget [limit default-budget])
  (define entry (get-binding 'normal-declaration p name))
  (with-limit limit
    (lambda ()
      (core->datum (normalize (Global (binding-id entry) name)
                              (reveal-of (program-signature p)))))))
(define (as-stx x) (if (syntax? x) x (datum->syntax #f x)))
(define (normal-expression p term type #:budget [limit default-budget])
  (define sig (program-signature p))
  (with-limit limit
    (lambda ()
      (define-values (t a) (check-closed (as-stx term) (as-stx type) sig))
      (core->datum (normalize t (reveal-of sig))))))
(define (definitionally-equal? p left right type #:budget [limit default-budget])
  (define sig (program-signature p))
  (with-limit limit
    (lambda ()
      (define-values (l a) (check-closed (as-stx left) (as-stx type) sig))
      (define-values (r b) (check-closed (as-stx right) (as-stx type) sig))
      (convertible? l r (reveal-of sig)))))

(module+ main
  (command-line #:program "pre-pie"
    #:args (filename)
    (define p (read-program-file filename))
    (for ([name (in-list (program-declarations p))])
      (printf "~s : ~s = ~s\n" name (declaration-type p name) (normal-declaration p name)))))
