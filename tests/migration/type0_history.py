"""Exact temporary-source adaptations for the public Type0 rename.

Old Base reserved U by its spelling and did not permit it as a binder.
Every listed occurrence was audited as a use of that old universe token,
not a host/local identifier, quoted datum, alias or string. The list is
line-specific after the existing historical cons/match/import adapters.
Both directions insist on the complete expected line before changing it.
No whole-tree, regex or unreviewed binding rewrite is performed here;
pinned originals and raw .pp/Kernel input are never passed to this helper.
"""
from pathlib import Path

PINNED = {'basic.rkt': [(2,
                '(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)',
                '(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)'),
               (4, '(: first (Pi ([p : Marked]) U))', '(: first (Pi ([p : Marked]) Type0))'),
               (15, '(: id (Pi ([A : U] [x : A]) A))', '(: id (Pi ([A : Type0] [x : A]) A))'),
               (17, '(define (id2 [A : U] [x : A]) : A x)', '(define (id2 [A : Type0] [x : A]) : A x)'),
               (37,
                '(match-define (list a b) (ann (pack Word (pack Word null)) (List U U)))',
                '(match-define (list a b) (ann (pack Word (pack Word null)) (List Type0 Type0)))'),
               (38, '(: pick-a U)', '(: pick-a Type0)')],
 'ctp/endomorphisms.rkt': [(3, '(: E U)', '(: E Type0)'),
                           (5, '(: EArr U)', '(: EArr Type0)'),
                           (13, '(: PointEq (-> EArr EArr U))', '(: PointEq (-> EArr EArr Type0))'),
                           (30, '(: DoubleArr U)', '(: DoubleArr Type0)'),
                           (112, '  ([eq : (-> EArr EArr U)]', '  ([eq : (-> EArr EArr Type0)]')],
 'hygiene.rkt': [(10, '(: id (Π ([A : U] [x : A]) A))', '(: id (Π ([A : Type0] [x : A]) A))'),
                 (12, '(define (inline-id [A : U] [x : A]) : A x)', '(define (inline-id [A : Type0] [x : A]) : A x)'),
                 (13,
                  '(: exact (Pi ([A : U] [x : A]) (= A (id A x) (inline-id A x))))',
                  '(: exact (Pi ([A : Type0] [x : A]) (= A (id A x) (inline-id A x))))')],
 'inline-equivalence.rkt': [(2, '(: id (Π ([A : U] [x : A]) A))', '(: id (Π ([A : Type0] [x : A]) A))'),
                            (4,
                             '(define (id-inline [A : U] [x : A]) : A x)',
                             '(define (id-inline [A : Type0] [x : A]) : A x)')],
 'lists.rkt': [(28, '(: get-type (-> (List U Word) U))', '(: get-type (-> (List Type0 Word) Type0))'),
               (29,
                '(define (get-type xs) (split xs (z U) ((a b) a)))',
                '(define (get-type xs) (split xs (z Type0) ((a b) a)))'),
               (31,
                '(define (shadow [Null : U] [null : Null]) : (List Null)',
                '(define (shadow [Null : Type0] [null : Null]) : (List Null)'),
               (34,
                '  (ann (pack Word (pack (-> Word Word) null)) (List U U)))',
                '  (ann (pack Word (pack (-> Word Word) null)) (List Type0 Type0)))'),
               (35, '(: one-type U)', '(: one-type Type0)'),
               (39,
                '(: large-alias (-> (= U Word Word) (Id U Word Word)))',
                '(: large-alias (-> (= Type0 Word Word) (Id Type0 Word Word)))'),
               (41,
                '(: pair-alias (-> (Pairof U Word) (Pair U Word)))',
                '(: pair-alias (-> (Pairof Type0 Word) (Pair Type0 Word)))'),
               (47,
                '(match-define (list _ chosen-type _) (ann (pack Word (pack Word (pack Word null))) (List U U U)))',
                '(match-define (list _ chosen-type _) (ann (pack Word (pack Word (pack Word null))) (List Type0 Type0 '
                'Type0)))'),
               (48, '(: chosen-type-check U)', '(: chosen-type-check Type0)')],
 'modules/client.rkt': [(5,
                         '(record another ([T : U] [v : T] [e : (= T v v)]) #:type-name Other)',
                         '(record another ([T : Type0] [v : T] [e : (= T v v)]) #:type-name Other)')],
 'negative/dependent-constructor.rkt': [(2,
                                         '(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)',
                                         '(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name '
                                         'Marked)')],
 'negative/forward-field.rkt': [(2,
                                 '(record marked ([x : A] [A : U]) #:type-name Marked)',
                                 '(record marked ([x : A] [A : Type0]) #:type-name Marked)')],
 'negative/inline-forward.rkt': [(2,
                                  '(define (wrong [x : A] [A : U]) : A x)',
                                  '(define (wrong [x : A] [A : Type0]) : A x)')],
 'negative/large-as-small.rkt': [(2,
                                  '(record marked ([A : U] [x : A]) #:type-name Marked)',
                                  '(record marked ([A : Type0] [x : A]) #:type-name Marked)'),
                                 (3, '(: bad U)', '(: bad Type0)')],
 'negative/list-large-as-small.rkt': [(2, '(: bad U)', '(: bad Type0)'),
                                      (3, '(define bad (List U))', '(define bad (List Type0))')],
 'negative/motive-wrong.rkt': [(2,
                                '(record marked ([A : U] [x : A]) #:type-name Marked)',
                                '(record marked ([A : Type0] [x : A]) #:type-name Marked)')],
 'negative/opaque-reveal.rkt': [(2,
                                 '(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)',
                                 '(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)')],
 'negative/pattern-arity.rkt': [(2,
                                 '(record marked ([A : U] [x : A]) #:type-name Marked)',
                                 '(record marked ([A : Type0] [x : A]) #:type-name Marked)'),
                                (3, '(define (wrong [p : Marked]) : U', '(define (wrong [p : Marked]) : Type0')],
 'negative/schema-export.rkt': [(2,
                                 '(record marked ([A : U] [x : A]) #:type-name Marked)',
                                 '(record marked ([A : Type0] [x : A]) #:type-name Marked)')],
 'negative/top-match-duplicate.rkt': [(2, '(: a U)', '(: a Type0)'),
                                      (4,
                                       '(match-define (list a) (ann (pack Word null) (List U)))',
                                       '(match-define (list a) (ann (pack Word null) (List Type0)))')],
 'negative/type-value-collision.rkt': [(3, '(: Marked U)', '(: Marked Type0)')],
 'negative/value-type-collision.rkt': [(2, '(: Marked U)', '(: Marked Type0)')],
 'quickstart.rkt': [(3, '  ([A : U] [x : A] [proof : (= A x x)])', '  ([A : Type0] [x : A] [proof : (= A x x)])')],
 'records.rkt': [(2,
                  '(record marked ([A : U] [x : A] [proof : (= A x x)]) #:type-name Marked)',
                  '(record marked ([A : Type0] [x : A] [proof : (= A x x)]) #:type-name Marked)'),
                 (8,
                  '(: pass-ctor (-> (Pi ([A : U] [x : A] [p : (= A x x)]) Marked)',
                  '(: pass-ctor (-> (Pi ([A : Type0] [x : A] [p : (= A x x)]) Marked)'),
                 (9,
                  '                 (Pi ([A : U] [x : A] [p : (= A x x)]) Marked)))',
                  '                 (Pi ([A : Type0] [x : A] [p : (= A x x)]) Marked)))'),
                 (11,
                  '(: constructor (Pi ([A : U] [x : A] [p : (= A x x)]) Marked))',
                  '(: constructor (Pi ([A : Type0] [x : A] [p : (= A x x)]) Marked))'),
                 (13,
                  '(: pass-proj (-> (Pi ([p : Marked]) U) (Pi ([p : Marked]) U)))',
                  '(: pass-proj (-> (Pi ([p : Marked]) Type0) (Pi ([p : Marked]) Type0)))'),
                 (15, '(: projection (Pi ([p : Marked]) U))', '(: projection (Pi ([p : Marked]) Type0))'),
                 (27,
                  '                (Pi ([B : U]) (= (marked-A p) (marked-x p) (marked-x p)))))',
                  '                (Pi ([B : Type0]) (= (marked-A p) (marked-x p) (marked-x p)))))')]}

SHARED = {'fixtures/provider.rkt': [(2, '(: Public U)', '(: Public Type0)')],
 'fixtures/same-source.rkt': [(2,
                               '(record marked ([A : U] [x : A] [p : (= A x x)]) #:type-name Marked)',
                               '(record marked ([A : Type0] [x : A] [p : (= A x x)]) #:type-name Marked)'),
                              (5,
                               '(define (signed-id [A : U] [x : A]) : A x)',
                               '(define (signed-id [A : Type0] [x : A]) : A x)'),
                              (6,
                               '(: separate-id (Pi ([A : U] [x : A]) A))',
                               '(: separate-id (Pi ([A : Type0] [x : A]) A))')],
 'negative/large-type.rkt': [(2,
                              '(record marked ([A : U] [x : A]) #:type-name Marked)',
                              '(record marked ([A : Type0] [x : A]) #:type-name Marked)'),
                             (3, '(: Bad U)', '(: Bad Type0)')],
 'negative/opacity.rkt': [(2, '(: Hidden U)', '(: Hidden Type0)')]}

def _adapt(root, manifest, reverse=False):
    for relative, rows in manifest.items():
        path = Path(root) / relative
        text = path.read_text()
        lines = text.splitlines(keepends=True)
        seen = set()
        for i, old, new in rows:
            if i in seen:
                raise SystemExit("duplicate audited universe line: " + relative)
            seen.add(i)
            if reverse:
                old, new = new, old
            ending = "\n" if lines[i-1].endswith("\n") else ""
            if lines[i-1] != old + ending:
                raise SystemExit(f"unexpected audited universe line: {relative}:{i}")
            lines[i-1] = new + ending
        path.write_text("".join(lines))

def migrate_pinned_surface(root):
    _adapt(root, PINNED)

def restore_reference_surface(root):
    _adapt(root, SHARED, reverse=True)

def public_diagnostic(message):
    # These are the two exact dedicated universe diagnostics rendered by
    # the Base surface. Preserve old stock diagnostics on reference tests.
    return {
        "large type is not an inhabitant of U": "large type is not an inhabitant of Type0",
        "U is a large type, not an inhabitant of U": "Type0 is a large type, not an inhabitant of Type0",
        "U is a large type": "Type0 is a large type",
    }.get(message, message)
