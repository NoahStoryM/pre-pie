"""Isolated surface-only candidate (explicitly changes source ann meaning)."""
from pathlib import Path
import hashlib
p=Path("private/surface.rkt")
s=p.read_text()
assert hashlib.sha256(s.encode()).hexdigest()=="dcb1551bc8788a524483d91a356f46c0d73a004c5d34cd4e50c5a5d1bcd15113"
old="""               [_ (if (null? rest) (go op)
                      (like s (map go (cons op rest))))])])]"""
new="""               [_ (if (null? rest) (go op)
                      (let* ([expanded (if (identifier? op) op (outer-expand op (sub1 fuel)))]
                             [special (compile-immediate expanded rest)])
                        (or special (like s (map go (cons expanded rest))))))])])]"""
assert s.count(old)==1
s=s.replace(old,new)
mark='    (define (compile-list args mode)'
fragment="""    ;; Isolated experimental application-directed specialization. No change
    ;; to ordinary independent lambda/ann or trusted Core. A syntactic ann
    ;; in direct operator position is NOT a whole Pi judgment (policy study).
    (define (compile-immediate rator args)
      (define (auth? op tag)
        (and (identifier? op) (eq? (keyword op) tag)
             (not (local-ref op locals)) (not (global-ref op globals))))
      ;; return term binders, independent type telescope binders/types,
      ;; result annotation, bodies. No guess from aliases.
      (define parsed
        (match (syntax->list rator)
          [(list op gs colon result bodies ...)
           #:when (and (auth? op 'lambda) (eq? (keyword colon) ':))
           (define fs (groups gs rator))
           (list (map car fs) fs result bodies)]
          [(list op lambda-expr pi-expr)
           #:when (auth? op 'ann)
           (match (list (syntax->list lambda-expr) (syntax->list pi-expr))
             [(list (list lam xs bodies ...) (list pi gs result))
              #:when (and (auth? lam 'lambda) (auth? pi 'Pi)
                          (let ([ls (syntax->list xs)]) (and ls (andmap identifier? ls)))
                          (pair? bodies))
              (define fs (groups gs rator))
              (and (= (length fs) (length (syntax->list xs)))
                   (list (syntax->list xs) fs result bodies))]
             [_ #f])]
          [(list op xs bodies ...)
           #:when (and (auth? op 'lambda)
                       (let ([ls (syntax->list xs)]) (and ls (andmap identifier? ls)))
                       (pair? bodies))
           (list (syntax->list xs) #f #f bodies)]
          [_ #f]))
      (and parsed
        (let* ([xs (car parsed)] [fs (cadr parsed)] [result (caddr parsed)] [bodies (cadddr parsed)]
               [n (length xs)] [take-n (min n (length args))])
          (and (positive? n) (positive? take-n)
            (let ()
              (when (and (not fs) (< take-n n))
                (raise-syntax-error 'pre-pie "experimental bare partial specialization requires domain annotations" s))
              (define-values (ids term-env) (abstract-bind xs locals rator))
              (define type-names (if fs (map car fs) xs))
              (define-values (ignored ty-validated) (abstract-bind type-names locals rator))
              (define (env-prefix names i)
                (append (for/list ([a (take names i)] [id (take ids i)] #:unless (wildcard? a))
                          (cons a id)) locals))
              (define compiled-domains
                (and fs (for/list ([f fs] [i (in-naturals)])
                          (compile-term (cadr f) (env-prefix type-names i) globals records (sub1 fuel)))))
              ;; Supplied arguments stay in caller scope. Only their
              ;; expected domain uses prior actual binder identities.
              (define bindings
                (for/list ([arg (take args take-n)] [id ids] [i (in-naturals)])
                  (list id
                    (if fs
                        (let ([t (list-ref compiled-domains i)] [raw-t (cadr (list-ref fs i))])
                          (like arg (list 'ann
                            (compile-expected arg raw-t t locals globals records (sub1 fuel)) t)))
                        (compile-term arg locals globals records (sub1 fuel))))))
              (define body (sequence-body bodies rator (map car term-env)))
              (define final-type (and fs (compile-term result (env-prefix type-names n) globals records (sub1 fuel))))
              (define value (if fs
                                (compile-expected body result final-type term-env globals records (sub1 fuel))
                                (compile-term body term-env globals records (sub1 fuel))))
              (define rest-ids (drop ids take-n))
              (define applied-body
                (if fs
                    (if (null? rest-ids)
                        (like rator (list 'ann value final-type))
                        (like rator (list 'ann (like rator (list 'lambda rest-ids value))
                          (like rator (list 'Pi
                            (for/list ([id rest-ids] [t (drop compiled-domains take-n)])
                              (list id ': t)) final-type)))))
                    value))
              (define closed (for/fold ([out applied-body]) ([b (in-list (reverse bindings))])
                               (like rator (list '#%local-definitions (list b) out))))
              (if (> (length args) n)
                  (like s (cons closed (map go (drop args n))))
                  closed))))))
"""
assert s.count(mark)==1
p.write_text(s.replace(mark,fragment+mark))
