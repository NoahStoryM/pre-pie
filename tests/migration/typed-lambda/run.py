"""Run the actual Base typed-definition and expression-ascription fixtures."""
from pathlib import Path
import os
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RACKET = os.environ.get("RACKET", "racket")
forms = ["inline", "anonymous", "ascription", "separate", "inline-variable", "nested-head", "nested-lambda"]
positives = [HERE / "forms" / (name+".rkt") for name in forms] + [
    HERE/"positive.rkt", HERE/"client.rkt"
]
negatives = {
    "ann-body.rkt": "type mismatch",
    "double-header.rkt": "duplicate mathematical binding",
    "duplicate.rkt": "invalid or duplicate mathematical binders",
    "forward-domain.rkt": "unbound mathematical name",
    "inner-annotation.rkt": "type mismatch",
    "large-type.rkt": "large type is not an inhabitant of U",
    "macro-top.rkt": "expected record or annotated definition",
    "malformed.rkt": "expected [name : type]",
    "malformed-ann-lambda.rkt": "invalid or duplicate mathematical binders",
    "malformed-ann-application.rkt": "invalid or duplicate mathematical binders",
    "malformed-ann-arrow.rkt": "invalid or duplicate mathematical binders",
    "malformed-ann-inherited.rkt": "invalid or duplicate mathematical binders",
    "malformed-ann-inherited-arrow.rkt": "invalid or duplicate mathematical binders",
    "nested-ann.rkt": "type mismatch",
    "nested-bad.rkt": "type mismatch",
    "opaque.rkt": "type mismatch",
    "outer-annotation.rkt": "type mismatch",
    "private.rkt": "private proof introduction",
    "typed-domain.rkt": "type mismatch",
    "typed-large-value.rkt": "type mismatch",
    "typed-under-outer.rkt": "type mismatch",
    "untyped-top.rkt": "expected record or annotated definition",
    "zero-body.rkt": "type mismatch",
    "inline-variable-bad.rkt": "type mismatch",
    "inline-variable-extra.rkt": "annotated variable definition needs one expression",
    "inline-variable-double.rkt": "duplicate mathematical binding",
    "inline-variable-opaque.rkt": "type mismatch",
    "nested-head-duplicate.rkt": "invalid or duplicate mathematical binders",
    "nested-head-forward.rkt": "unbound mathematical name",
    "nested-head-untyped.rkt": "bad definition header",
    "list-shadow.rkt": "List pattern needs visible List type",

}
with tempfile.TemporaryDirectory(prefix="prepie-typed-lambda-") as td:
    tmp = Path(td)
    (tmp/"pre-pie").symlink_to(ROOT, target_is_directory=True)
    base_env = os.environ | {"PLTCOLLECTS": str(tmp)+os.pathsep,
                              "PREPIE_PRINT_EXPANSION": "1"}

    def run(module, audit):
        return subprocess.run([RACKET, str(module)], cwd=ROOT,
                              env=base_env | {"PREPIE_VERIFY_SOURCE": "1" if audit else "0"},
                              capture_output=True, text=True, timeout=240)

    def compare(left, right):
        p = subprocess.run([RACKET, str(HERE.parent/"scoped-diff.rkt"), str(ROOT),
                            str(left), str(right)], cwd=ROOT,
                           capture_output=True, text=True, timeout=240)
        assert p.returncode == 0 and "exact scoped declarations" in p.stdout, (p.stdout,p.stderr)
        print(p.stdout.strip(), flush=True)

    for module in positives:
        traces = []
        for audit in (False, True):
            p = run(module, audit)
            assert p.returncode == 0, (module, audit, p.stdout, p.stderr)
            blocks = re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",
                                p.stdout, flags=re.S)
            assert blocks, (module,audit)
            checks = p.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")
            assert checks == (len(blocks) if audit else 0), (module, audit, checks)
            out = tmp/f"{module.stem}-{audit}.pp"
            out.write_text(blocks[-1], encoding="utf-8")
            traces.append(out)
        compare(*traces)
        print("PASS positive", module.name, "(source and independent audit)", flush=True)

    # Exact checked type/body, not just equivalent examples or same output.
    for name in forms[1:]:
        compare(tmp/"inline-True.pp", tmp/f"{name}-True.pp")
        print("PASS exact canonical", name, flush=True)

    for name, diagnostic in negatives.items():
        module = HERE/"negative"/name
        for audit in (False, True):
            p = run(module, audit)
            assert p.returncode != 0 and diagnostic in p.stderr, (module,audit,p.stdout,p.stderr)
            assert "budget exhausted" not in p.stderr, p.stderr
            if name.startswith("malformed-ann-"):
                assert "contract violation" not in p.stderr, p.stderr
            assert re.search(re.escape(name)+r":\d+:\d+:", p.stderr),p.stderr
        print("PASS negative", name, "(source and audit refusal with source location)", flush=True)

print(f"PASS typed lambda: {len(positives)} positive + {len(negatives)} negative in both modes, "
      f"{len(forms)-1} exact notation comparisons", flush=True)
