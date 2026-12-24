#lang racket/base
(require racket/file racket/port racket/runtime-path racket/match racket/list
         "bridge.rkt" "../verify.rkt" "../../../../private/core.rkt"
         "../../dependent-records/surface.rkt")
(define-runtime-path base "../..")
(define (read-datums path)
  (call-with-input-file (build-path base path) (lambda (p) (port->list read p))))
(define prior (read-datums "ctp/category.pp"))
(define ds (append prior (expand-records (read-datums "dependent-records/ctp-records.pp") #:context prior)))
(define source (with-output-to-string (lambda () (for ([d ds]) (write d) (newline)))))
(define-values (s declarations steps)
  (export/evidence (source-forms (open-input-string source)) #:budget 100000000))
;; Counts TREE OCCURRENCES, not memory or normalization work.
;; Memoizing by object identity only avoids traversing the same immutable object.
(define seen (make-hasheq))
(define (add . xs) (apply map + xs))
(define (stats t)
  (hash-ref! seen t
    (lambda ()
      (match t
        [(Ann e a) (match-define (list er ea ee ed) (stats e))
                   (match-define (list ar aa ae ad) (stats a))
                   (list (+ 1 er ar) (+ 1 ea aa) ee
                         (+ ed ad (if (and (Ann? e) (equal? (Ann-type e) a)) 1 0)))]
        [(or (Pi a b) (Sigma a b) (Pack a b) (App a b))
         (add '(1 0 1 0) (stats a) (stats b))]
        [(or (Id a b c) (Split a b c) (J a b c))
         (add '(1 0 1 0) (stats a) (stats b) (stats c))]
        [(Lam b) (add '(1 0 1 0) (stats b))]
        [_ '(1 0 1 0)]))))
(define (counts d) (add (stats (Decl-type d)) (stats (Decl-body d))))
(printf "53 declaration totals (evidence nodes, Ann nodes, erased nodes, adjacent identical Ann types): ~s\n"
        (apply add (map counts declarations)))
(define td (findf (lambda (d) (eq? (Decl-name d) 'Tdemo)) declarations))
(printf "Tdemo: ~s\n" (counts td))
