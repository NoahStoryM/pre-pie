#lang racket/base
(require racket/match racket/port racket/cmdline
         "bridge.rkt" "scoped-evidence.rkt" "../verify.rkt"
         "../../../../private/core.rkt"
         (prefix-in old: "../../../../private/check.rkt")
         (prefix-in n: "../../../../private/normalize.rkt"))
(define (need b description) (unless b (error 'contrast "~a" description)))
(define (rename-core t map)
  (define (go t) (rename-core t map))
  (match t
    [(Global id name) (Global (hash-ref map id) name)]
    [(or (Pi a b) (Sigma a b) (Pack a b) (App a b))
     ((cond [(Pi? t) Pi] [(Sigma? t) Sigma] [(Pack? t) Pack] [else App]) (go a) (go b))]
    [(or (Id a b c) (Split a b c) (J a b c))
     ((cond [(Id? t) Id] [(Split? t) Split] [else J]) (go a) (go b) (go c))]
    [(Lam b) (Lam (go b))]
    [_ t]))
(define (measure thunk)
  (collect-garbage)
  (define t (current-inexact-milliseconds))
  (define results (call-with-values thunk list))
  (values results (- (current-inexact-milliseconds) t)))
(provide contrast)
(define (contrast forms budget #:prefix-rechecks? [prefix-rechecks? #t])
  (define-values (old-results old-ms)
    (measure (lambda () (n:call-with-budget budget (lambda () (old:elaborate forms))))))
  (define-values (ev-results ev-ms) (measure (lambda () (export/evidence forms #:budget budget))))
  (match-define (list new-sig ds steps) ev-results)
  (printf "stock/export pass (~a declarations); " (length ds)) (flush-output)
  (match-define (list old-sig old-names) old-results)
  (define-values (verified-results verify-ms)
    (measure (lambda () (recheck/evidence ds #:budget budget))))
  (need (verified? (car verified-results)) "signature recheck")
  (display "independent signature pass; ") (flush-output)
  (need (equal? old-names (map Decl-name ds)) "ordered names")
  ;; Per-declaration independent recheck against its prefix. Compare erased
  ;; exact core/types to stock checker; explicitly obtain opaque body BEFORE
  ;; add-declaration hides it. This separate check is not aggregate timed above.
  (define-values (old-empty _) (old:elaborate '()))
  (define ids (make-hasheq))
  (let loop ([fs forms] [remaining ds] [os old-empty] [prefix '()])
    (unless (null? remaining)
      (define d (car remaining))
      (define annotation (car fs))
      (define def (cadr fs))
      (define a (caddr (syntax->list annotation)))
      (match-define (list kind lhs source-body) (syntax->list def))
      (define body
        (if (pair? (syntax-e lhs))
            (quasisyntax/loc def (lambda (#,@(cdr (syntax->list lhs))) #,source-body))
            source-body))
      (define-values (old-t old-a)
        (n:call-with-budget budget (lambda () (old:check-closed body a os))))
      (need (equal? (erase-evidence (Decl-body d)) (rename-core old-t ids)) (list 'term (Decl-name d)))
      (need (equal? (erase-evidence (Decl-type d)) (rename-core old-a ids)) (list 'type (Decl-name d)))
      (when prefix-rechecks?
        (define prefix-sig (recheck/evidence prefix #:budget budget))
        (define c (verify-term prefix-sig (Decl-body d) (Decl-type d) #:budget budget))
        (need (equal? (checked-term-term c) (erase-evidence (Decl-body d))) (list 'erasure (Decl-name d)))
        (need (equal? (checked-term-type c) (erase-evidence (Decl-type d))) (list 'type-erasure (Decl-name d))))
      (define-values (next nm)
        (n:call-with-budget budget (lambda () (old:add-declaration os annotation def))))
      (define b (old:lookup-declaration next nm))
      (need (and (eq? nm (Decl-name d)) (eq? (old:binding-transparent? b) (Decl-transparent? d))) "opacity identity")
      (hash-set! ids (old:binding-id b) (Decl-id d))
      (loop (cddr fs) (cdr remaining) next (append prefix (list d)))))
  (printf "PASS ~a declarations stock=~a ms export=~a ms recheck=~a ms traversal=~a\n"
          (length ds) old-ms ev-ms verify-ms steps))
(module+ main
  (define budget 10000000)
  (define prefix-rechecks? #t)
  (command-line #:once-each [("--budget") n "Fuel" (set! budget (string->number n))]
                [("--no-prefix-rechecks") "Keep aggregate independent signature recheck and exact producer erasure comparison" (set! prefix-rechecks? #f)]
                #:args files
    (for ([f files])
      (printf "~a: " f)
      (contrast (call-with-input-file f (lambda (in) (source-forms in f))) budget #:prefix-rechecks? prefix-rechecks?))))
