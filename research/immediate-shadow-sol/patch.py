"""Independent variant on exact #84 experimental surface; never apply production."""
from pathlib import Path
import hashlib
p=Path('private/surface.rkt');s=p.read_text();assert hashlib.sha256(s.encode()).hexdigest()=='2a8c0d94a9160c59f77dffe19beb521dcba206e595662c33e1478b985a81b272'
def replace(a,b):
 global s
 assert s.count(a)==1,(a,s.count(a));s=s.replace(a,b)
replace('''    (define-values (fresh-ids _) (bind actual env at))
    (define mappings
      (for/list ([x ids] [id fresh-ids] #:unless (wildcard? x)) (cons x id)))
    (values fresh-ids (append mappings env)))''','''    ;; Positional fresh binder per occurrence. The last source spelling wins.
    ;; Old bind remains strict for Record fields and patterns.
    (define fresh-ids
      (for/list ([x actual])
        (define-values (one _) (bind (list x) env at))
        (car one)))
    (define mappings
      (for/list ([x ids] [id fresh-ids] #:unless (wildcard? x)) (cons x id)))
    (values fresh-ids (append (reverse mappings) env)))''')
replace('''(take (map cons (map car fields) ids) i))''','''(reverse (take (map cons (map car fields) ids) i)))''')
replace('''                            #:unless (or (wildcard? x)
                                         (and dep? (mentions-any? (cadr f) (drop xs i)))))''','''                            #:unless (or (wildcard? x)
                                         (mentions-any? x (drop xs (add1 i)))
                                         (and dep? (mentions-any? (cadr f) (drop xs i)))))''')
replace('''          (match-define (list x t rhs) e)
          (define rhs*''','''          (match-define (list x t rhs) e)
          ;; Later same-name binding hides earlier saved visible List shape
          ;; even if the new binding is not itself known to be a List.
          (set! shapes (filter (lambda (v) (not (bound-identifier=? x (car v)))) shapes))
          (define rhs*''')
replace('''                (append (for/list ([a (take names i)] [id (take ids i)] #:unless (wildcard? a))
                          (cons a id)) locals))''','''                (append (reverse (for/list ([a (take names i)] [id (take ids i)] #:unless (wildcard? a))
                          (cons a id))) locals))''')
replace('''           (list (syntax->list xs) #f #f bodies)]''','''           ;; Collect contiguous naked lambda layers only; typed result
           ;; annotations and other expressions remain explicit barriers.
           (let loop ([prefix (syntax->list xs)] [body-list bodies])
             (match body-list
               [(list b)
                (match (syntax->list b)
                  [(list inner is bs ...)
                   #:when (and (auth? inner 'lambda)
                               (not (mentions-any? inner prefix))
                               (let ([ls (syntax->list is)])
                                 (and ls (andmap identifier? ls)))
                               (pair? bs) (not (eq? (keyword (car bs)) ':)))
                   (loop (append prefix (syntax->list is)) bs)]
                  [_ (list prefix #f #f body-list)])]
               [_ (list prefix #f #f body-list)]))]''')
# New spine search considers only actual compound rator shapes without
# performing further macro expansion (would duplicate on fallback).
replace('''[special (compile-immediate expanded rest)])''','''[special
                               (let spine ([rator expanded] [args rest])
                                 (or (compile-immediate rator args)
                                     (match (syntax->list rator)
                                       [(cons inner prior)
                                        #:when (and (pair? prior) (pair? (syntax-e inner)))
                                        (spine inner (append prior args))]
                                       [_ #f])))])''')
p.write_text(s)
