#lang racket/base
(require racket/match racket/cmdline "../../../main.rkt")
(provide lower-export)

;; Only these literal Pre-Pie carriers can be represented in the trial.
(define label '(-> Word Word Word))
(define select (list '-> label label label))
(define export-type (list '-> select label))
(define spec-type (list '-> select label 'U))

(define (unsupported t)
  (error 'lower-export "unsupported retained residual: ~s" t))

(define (lower-body arg t)
  (match t
    [(list 'lambda (list (? symbol? x))
       (list 'lambda (list (? symbol? y)) (? symbol? v)))
     (cond [(eq? x y) (unsupported t)]
           [(eq? x v) 0]
           [(eq? y v) 1]
           [else (unsupported t)])]
    [(list (list (? (lambda (head) (eq? head arg))) first) second)
     ;; false represents the first projection; true the second.
     (list 'if 'bit (lower-body arg second) (lower-body arg first))]
    [_ (unsupported t)]))

(define (lower-export filename entry spec certificate)
  (for ([name (in-list (list entry spec certificate))])
    (unless (symbol? name) (raise-argument-error 'lower-export "symbol?" name)))
  (define p (read-program-file filename))
  ;; Check the named algorithm against the literal carrier; then check the
  ;; exact theorem about that algorithm, not just a proof in the same file.
  (define normalized (normal-expression p entry export-type))
  (void (normal-expression p spec spec-type))
  (define input (gensym 'input))
  (define law (list 'Pi (list (list input ': select))
                    (list spec input (list entry input))))
  (void (normal-expression p certificate law))
  (match normalized
    [(list 'lambda (list (? symbol? arg)) body) (lower-body arg body)]
    [_ (unsupported normalized)]))

(module+ main
  (command-line #:program "lower-shared"
    #:args (filename entry spec cert)
    (write (lower-export filename (string->symbol entry)
                         (string->symbol spec) (string->symbol cert)))
    (newline)))
