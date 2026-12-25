from pathlib import Path
import hashlib
p=Path('private/surface.rkt');s=p.read_text()
assert hashlib.sha256(s.encode()).hexdigest()=='6e9146495a04a6bc55ec52d768ddbbf4dd62d774cbf27024e42425bc84012da8'
old="""              (define value (if fs
                                (compile-expected body result final-type term-env globals records (sub1 fuel))
                                (compile-term body term-env globals records (sub1 fuel))))"""
new="""              ;; The existing List-pattern adapter consumes visible shape
              ;; witnesses from compiled parameter domains. Use the scoped
              ;; canonical domain, not a re-expansion or the supplied value.
              ;; Only the newest source term binder can provide its shape.
              (define parameter-visible
                (if fs
                    (filter values
                      (for/list ([x xs] [f fs] [t compiled-domains] [i (in-naturals)]
                                 #:unless (or (wildcard? x)
                                              (mentions-any? x (drop xs (add1 i)))
                                              (mentions-any? (cadr f) (drop type-names i))))
                        (define shape (visible-list-shape (cadr f) t
                          (append (take type-names i) (map car locals))))
                        (and shape (cons x shape))))
                    '()))
              (define value (if fs
                                (compile-expected body result final-type term-env globals records (sub1 fuel)
                                                  parameter-visible)
                                (compile-term body term-env globals records (sub1 fuel))))"""
assert s.count(old)==1;p.write_text(s.replace(old,new))
# Already resolved domain types stay valid even if later source spelling is
# shadowed. This is the same lexical metadata rule independently used in #87;
# never reinterpret a raw type under the final telescope.
s=p.read_text()
old="""                            #:unless (or (wildcard? x)
                                         (mentions-any? x (drop xs (add1 i)))
                                         (and dep? (mentions-any? (cadr f) (drop xs i)))))"""
new="""                            #:unless (or (wildcard? x)
                                         (mentions-any? x (drop xs (add1 i)))))"""
assert s.count(old)==1;s=s.replace(old,new)
old="""                                 #:unless (or (wildcard? x)
                                              (mentions-any? x (drop xs (add1 i)))
                                              (mentions-any? (cadr f) (drop type-names i))))"""
new="""                                 #:unless (or (wildcard? x)
                                              (mentions-any? x (drop xs (add1 i)))))"""
assert s.count(old)==1;s=s.replace(old,new)
# A naked zero-binder, sole-body lambda is an identity wrapper. A typed
# zero lambda and body sequences remain explicit checking boundaries.
old="""      ;; return term binders, independent type telescope binders/types,
      ;; result annotation, bodies. No guess from aliases."""
new="""      (let zero-loop ()
        (match (syntax->list rator)
          [(list op gs sole)
           #:when (and (auth? op 'lambda) (equal? (syntax->list gs) '()))
           (set! rator sole)
           (zero-loop)]
          [_ (void)]))
      ;; return term binders, independent type telescope binders/types,
      ;; result annotation, bodies. No guess from aliases."""
assert s.count(old)==1;s=s.replace(old,new);p.write_text(s)
s=p.read_text()
old="""             ;; A type from an outer scope stays scoped to its canonical
             ;; identities. Only shadowing of the scrutinee key hides a
             ;; saved shape. Preserve the raw-type conservative same-group
             ;; policy for dependent telescope fields only."""
new="""             ;; A compiled type stays scoped to its canonical identities.
             ;; Only shadowing of the scrutinee key hides a saved shape;
             ;; future same-spelling binders do not rewrite older domains."""
assert s.count(old)==1;p.write_text(s.replace(old,new))
