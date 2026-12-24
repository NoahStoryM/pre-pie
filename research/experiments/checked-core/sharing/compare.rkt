#lang racket/base
(require racket/match racket/port racket/list racket/cmdline
         "precise.rkt" "../evidence/bridge.rkt" "../evidence/scoped-evidence.rkt"
         "../verify.rkt" "../../../../private/core.rkt"
         (prefix-in old: "../../../../private/check.rkt")
         (prefix-in n: "../../../../private/normalize.rkt"))
(provide compare-forms node-stats)
(define (need b description) (unless b (error 'compare "~a" description)))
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
;; Both counts are *tree occurrences*. Distinct objects are separately counted
;; by identity. This is not memory profiling or a proof of reduction sharing.
(define (node-stats ds)
  (define seen (make-hasheq))
  (define (add . xs) (apply map + xs))
  (define (go t)
    (hash-ref! seen t
      (lambda ()
        (match t
          [(Ann a b) (add '(1 1) (go a) (go b))]
          [(or (Pi a b) (Sigma a b) (Pack a b) (App a b))
           (add '(1 0) (go a) (go b))]
          [(or (Id a b c) (Split a b c) (J a b c))
           (add '(1 0) (go a) (go b) (go c))]
          [(Lam b) (add '(1 0) (go b))]
          [_ '(1 0)]))))
  (define total (apply add (cons '(0 0) (for/list ([d ds]) (add (go (Decl-type d)) (go (Decl-body d)))))))
  (append total (list (hash-count seen))))
(define (compare-forms forms budget #:prefix-rechecks? [prefix-rechecks? #t] #:coarse? [coarse? #f] #:trim-synth? [trim-synth? #t])
  (define-values (o old-ms)
    (measure (lambda () (n:call-with-budget budget (lambda () (old:elaborate forms))))))
  (define-values (e export-ms)
    (measure (lambda () (export/evidence forms #:budget budget))))
  (match-define (list old-sig names) o)
  (match-define (list new-sig coarse steps) e)
  (define-values (p projection-ms) (measure (lambda () (precise-declarations coarse #:trim-synth? trim-synth?))))
  (define ds (car p))
  (need (equal? names (map Decl-name ds)) "ordered names")
  (printf "stock/export pass (~a declarations); coarse~s precise~s\n"
          (length ds) (node-stats coarse) (node-stats ds)) (flush-output)
  (when coarse?
    (with-handlers ([n:exn:fail:budget? (lambda (_) (displayln "coarse verify: no judgment"))])
      (define-values (cs coarse-ms) (measure (lambda () (recheck/evidence coarse #:budget budget))))
      (need (verified? (car cs)) "coarse signature")
      (printf "coarse verify pass ~a ms\n" coarse-ms)))
  (define-values (v verify-ms) (measure (lambda () (recheck/evidence ds #:budget budget))))
  (need (verified? (car v)) "precise signature")
  (printf "precise verify pass; stock=~a export=~a projection=~a verify=~a ms traversal=~a\n"
          old-ms export-ms projection-ms verify-ms steps) (flush-output)
  ;; Different source checkers use distinct gensyms; compare exact
  ;; scoped core using globally consistent declaration-order renaming.
  (define-values (old-empty _) (old:elaborate '()))
  (define ids (make-hasheq))
  (let loop ([fs forms] [remaining ds] [previous coarse] [os old-empty] [prefix '()])
    (unless (null? remaining)
      (define d (car remaining))
      (define c0 (car previous))
      (define ann (car fs))
      (define def (cadr fs))
      (define a (caddr (syntax->list ann)))
      (match-define (list kind lhs rhs) (syntax->list def))
      (define body (if (pair? (syntax-e lhs)) (quasisyntax/loc def (lambda (#,@(cdr (syntax->list lhs))) #,rhs)) rhs))
      (define-values (old-t old-a) (n:call-with-budget budget (lambda () (old:check-closed body a os))))
      (need (equal? (erase-evidence (Decl-body d)) (rename-core old-t ids)) (list 'term (Decl-name d)))
      (need (equal? (erase-evidence (Decl-type d)) (rename-core old-a ids)) (list 'type (Decl-name d)))
      (need (equal? (erase-evidence (Decl-body d)) (erase-evidence (Decl-body c0))) "projection body erasure")
      (need (equal? (erase-evidence (Decl-type d)) (erase-evidence (Decl-type c0))) "projection type erasure")
      (when prefix-rechecks?
        (define v0 (recheck/evidence prefix #:budget budget))
        (define c (verify-term v0 (Decl-body d) (Decl-type d) #:budget budget))
        (need (equal? (checked-term-term c) (erase-evidence (Decl-body d))) "checked body")
        (need (equal? (checked-term-type c) (erase-evidence (Decl-type d))) "checked type"))
      (define-values (next nm) (n:call-with-budget budget (lambda () (old:add-declaration os ann def))))
      (define b (old:lookup-declaration next nm))
      (need (and (eq? nm (Decl-name d)) (eq? (old:binding-transparent? b) (Decl-transparent? d))) "opacity identity")
      (hash-set! ids (old:binding-id b) (Decl-id d))
      (loop (cddr fs) (cdr remaining) (cdr previous) next (append prefix (list d)))))
  (printf "PASS ~a precise declarations; exact stock/coarse erasure~a\n"
          (length ds) (if prefix-rechecks? " and independent prefix checks" "")))
(module+ main
  (define budget 10000000)
  (define prefixes? #t)
  (define coarse? #f)
  (define trim-synth? #t)
  (command-line
    #:once-each
    [("--budget") n "Fuel" (set! budget (string->number n))]
    [("--no-prefix-rechecks") "Aggregate only plus exact erasure" (set! prefixes? #f)]
    [("--compare-coarse") "Recheck coarse before precise" (set! coarse? #t)]
    [("--check-only") "Conservative variant: prune only in checking position" (set! trim-synth? #f)]
    #:args files
    (for ([f files])
      (printf "~a: " f)
      (compare-forms (call-with-input-file f (lambda (in) (source-forms in f))) budget
                     #:prefix-rechecks? prefixes? #:coarse? coarse? #:trim-synth? trim-synth?))))
