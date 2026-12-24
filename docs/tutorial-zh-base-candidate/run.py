"""Run all tutorial modules against the consolidated candidate, optionally recheck traces."""
from pathlib import Path
import argparse
import os
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SURFACE = ROOT / "research/experiments/base-surface-next"
RACKET = os.environ.get("RACKET", "racket")
PARSER = argparse.ArgumentParser(description=__doc__)
PARSER.add_argument("--recheck", action="store_true",
                    help="replay every positive checked source closure through #55 and #58")
ARGS = PARSER.parse_args()
ENV = os.environ | {
    "PLTCOLLECTS": str(SURFACE) + os.pathsep,
    "PREPIE_PRINT_EXPANSION": "1" if ARGS.recheck else "0",
}
POS = [HERE/"examples"/name for name in [
    "01-functions.rkt", "02-products.rkt", "03-records.rkt",
    "04-equality.rkt", "05-provider.rkt", "05-facade.rkt", "05-client.rkt",
]]
POS += [SURFACE/"examples/ctp"/name for name in ["endomorphisms.rkt", "client.rkt"]]
NEG = {
    "01-universe.rkt": "U is a large type, not an inhabitant of U",
    "02-false-refl.rkt": "type mismatch",
    "03-private-marker.rkt": "private proof introduction",
    "04-large-refl.rkt": "U is a large type, not an inhabitant of U",
    "05-opaque.rkt": "type mismatch",
    "06-opaque-J.rkt": "type mismatch",
    "07-no-eta.rkt": "type mismatch",
    "08-no-thunk.rkt": "type mismatch",
    "09-cons-synth.rkt": "pack needs a Sigma type to check against",
    "10-list-tail.rkt": "type mismatch",
    "11-large-record.rkt": "large type is not an inhabitant of U",
    "12-type-name.rkt": "#:type-name Type",
    "13-wrong-proof.rkt": "type mismatch",
    "14-motive-limit.rkt": "expected result not syntactically available",
    "15-schema-export.rkt": "provided identifier is not defined or required",
    "16-ann-definition-limit.rkt": "expected record or annotated definition",
    "17-struct-limit.rkt": "expected record or annotated definition",
}
CHECKS = [
    (ROOT/"research/experiments/checked-core/evidence/file-check.rkt",
     "independent signature pass"),
    (ROOT/"research/experiments/checked-core/sharing/compare.rkt",
     "precise verify pass"),
]

def run(args):
    return subprocess.run(args, cwd=ROOT, env=ENV, capture_output=True,
                          text=True, timeout=180)

with tempfile.TemporaryDirectory(prefix="prepie-tutorial-base-") as tmp:
    tasks = [(str(p.relative_to(ROOT)), p) for p in POS]
    snippets = re.findall(r"```racket\n(#lang pre-pie\n.*?)```",
                          (HERE/"README.md").read_text(encoding="utf-8"), flags=re.S)
    # The full runnable README modules (not the explicitly labelled excerpts)
    # are exercised as exact source, not merely a similar example.
    assert len(snippets) == 2, "review the README standalone examples"
    for i, source in enumerate(snippets, 1):
        module = Path(tmp)/f"README-standalone-{i}.rkt"
        module.write_text(source, encoding="utf-8")
        tasks.append((module.name, module))
    for i, (rel, module) in enumerate(tasks):
        r = run([RACKET, str(module)])
        assert r.returncode == 0, (rel, r.stdout, r.stderr)
        if ARGS.recheck:
            blocks = re.findall(
                r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",
                r.stdout, flags=re.S,
            )
            assert blocks, rel
            trace = Path(tmp) / f"{i:02d}.pp"
            trace.write_text(blocks[-1], encoding="utf-8")
            for checker, expected in CHECKS:
                assert checker.is_file(), checker
                e = run([RACKET, str(checker), "--budget", "100000000",
                         "--no-prefix-rechecks", str(trace)])
                assert e.returncode == 0 and expected in e.stdout, (rel, e.stdout, e.stderr)
                print(e.stdout.strip().replace(str(trace), rel), flush=True)
        print("PASS", rel, flush=True)
    for rel, expected in NEG.items():
        module = HERE/"examples/negative"/rel
        r = run([RACKET, str(module)])
        assert r.returncode != 0 and expected in r.stderr, (rel, r.stdout, r.stderr)
        assert "budget exhausted" not in r.stderr, r.stderr
        assert re.search(re.escape(rel) + r":\d+:\d+:", r.stderr), r.stderr
        print("PASS negative/" + rel + " [" + expected + "; source location]", flush=True)

print(f"{len(POS)} positive modules + {len(snippets)} README modules + {len(NEG)} negative = "
      f"{len(POS)+len(snippets)+len(NEG)} instantiation checks passed"
      + ("; #55 and #58 independent trace replay" if ARGS.recheck else ""), flush=True)
