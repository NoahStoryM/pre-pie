from pathlib import Path
import hashlib
p=Path('private/surface.rkt');s=p.read_text()
assert hashlib.sha256(s.encode()).hexdigest()=='1cd5a3720d307e76420cc3bfb80ccf37f47e732dbbeb711ade355e8eb74530b4'
a='''(let* ([expanded (if (identifier? op) op (outer-expand op (sub1 fuel)))]
                             [special
                               (let spine ([rator expanded] [args rest])
                                 (or (compile-immediate rator args)
                                     (match (syntax->list rator)
                                       [(cons inner prior)
                                        #:when (and (pair? prior) (pair? (syntax-e inner)))
                                        (spine inner (append prior args))]
                                       [_ #f])))])
                        (or special (like s (map go (cons expanded rest)))))'''
b='''(let ()
                        ;; Expand the operator at each contiguous spine layer
                        ;; exactly once. Preserve the expanded syntax for ordinary
                        ;; fallback instead of replaying native transformers.
                        (define-values (special refreshed)
                          (let spine ([candidate op] [args rest])
                            (define rator (if (identifier? candidate) candidate
                                              (outer-expand candidate (sub1 fuel))))
                            (define immediate (compile-immediate rator args))
                            (if immediate (values immediate rator)
                                (match (syntax->list rator)
                                  [(cons inner prior)
                                   #:when (and (pair? prior) (pair? (syntax-e inner)))
                                   (define-values (sol inner*) (spine inner (append prior args)))
                                   (values sol (like rator (cons inner* prior)))]
                                  [_ (values #f rator)]))))
                        (or special (like s (map go (cons refreshed rest)))))'''
assert s.count(a)==1
p.write_text(s.replace(a,b))
