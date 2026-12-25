from pathlib import Path
import hashlib
p=Path('private/surface.rkt');s=p.read_text()
assert hashlib.sha256(s.encode()).hexdigest()=='63bd754fe841f3dade47cfd29a740d63fe981e45abe714032e49c7784b4cfdaf'
old='''#:when (and (pair? prior) (pair? (syntax-e inner)))
                                   (define-values (sol inner*)'''
new='''#:when (pair? (syntax-e inner))
                                   (define-values (sol inner*)'''
assert s.count(old)==1;p.write_text(s.replace(old,new))
