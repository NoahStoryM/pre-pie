from pathlib import Path
import os, subprocess, tempfile
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RACKET = os.environ.get('RACKET', 'racket')
COMMON = HERE / 'common.rkt'
NEG = [
 ('return-type-as-value', '(: bad (Pi ([A : U] [x : A]) A)) (define (bad A x) A)', 'type mismatch'),
 ('refl-missing-type', '(: bad (Pi ([w : Word]) (Id Word w w))) (define (bad w) (refl w))', 'type mismatch'),
 ('reverse-refl', '(: bad (Pi ([A : U] [x : A] [y : A] [p : (Id A x y)]) (Id A y x))) (define (bad A x y p) (refl A x))', 'type mismatch'),
 ('naked-lambda', '(: bad (-> Word Word)) (define bad ((lambda (W) (ann (lambda (w) w) (-> W Word))) (ann Word U)))', 'lambda needs a Pi type to check against'),
 ('universal-cast', '(: bad (Pi ([W : U] [w : W]) Word)) (define (bad W w) w)', 'type mismatch'),
 ('hprop-small', '(: bad U) (define bad (Sigma ([T : U]) (IsProp T)))', 'large type is not an inhabitant of U'),
 ('proof-relevance', '(: bad (Pi ([A : U] [P : (-> A U)] [x : A] [p : (P x)] [q : (P x)]) (Id (MemberRep A P) (cons x p) (cons x q)))) (define (bad A P x p q) (refl (MemberRep A P) (cons x p)))', 'type mismatch'),
 ('box-not-implemented', '(: bad (-> (Box Word) Word)) (define (bad x) x)', 'unbound mathematical name'),
 ('no-unannotated-define', '(define bad (ann Word U))', 'expected record or annotated definition'),
 ('word-literal', '(: bad Word) (define bad 0)', 'expected a mathematical expression'),
 ('opaque-convert', '(: Hidden U) (define-opaque Hidden Word) (: bad (-> Hidden Word)) (define (bad x) x)', 'type mismatch'),
 ('small-refl', '(: bad (Id U Word Word)) (define bad (refl U Word))', 'U is a large type, not an inhabitant of U'),
]
for collection in ('pre-pie-surface','base-surface-next'):
    env = os.environ | {'PLTCOLLECTS': str(ROOT/'research/experiments'/collection) + os.pathsep}
    def run(path):
        return subprocess.run([RACKET, str(path)], cwd=ROOT, env=env, text=True, capture_output=True, timeout=180)
    for path in [COMMON] + ([HERE/'base.rkt'] if collection == 'base-surface-next' else []):
        p = run(path)
        assert p.returncode == 0, (collection, path, p.stderr)
        print('PASS', collection, path.name)
    with tempfile.TemporaryDirectory(prefix='prepie-qa-') as tmp:
        for label, suffix, diagnostic in NEG:
            path = Path(tmp)/(label+'.rkt')
            path.write_text(COMMON.read_text(encoding='utf-8') + '\n' + suffix + '\n', encoding='utf-8')
            p=run(path)
            assert p.returncode != 0 and diagnostic in p.stderr and 'budget exhausted' not in p.stderr, (collection, label, p.stderr)
            print('PASS', collection, label, diagnostic)
print('3 positive module instantiations, 24 negative diagnostics passed')
