"""Instantiate the tutorial without installing a collection."""
from pathlib import Path
import argparse
import os
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
RACKET = os.environ.get("RACKET", "racket")
PARSER = argparse.ArgumentParser(description=__doc__)
PARSER.add_argument("--recheck", action="store_true",
                    help="run the same modules through Base source check plus independent verifier")
PARSER.add_argument("--record-schema-candidate", action="store_true",
                    help="explicit #85 research-only transition: old schema-export negative becomes accepted")
ARGS = PARSER.parse_args()
POS = [HERE/"examples"/name for name in [
    "01-functions.rkt", "02-products.rkt", "03-records.rkt",
    "04-equality.rkt", "05-provider.rkt", "05-facade.rkt", "05-client.rkt",
    "06-math-library.rkt", "07-typed-lambda.rkt", "ctp/endomorphisms.rkt", "ctp/client.rkt",
]]
NEG = {
    "01-universe.rkt": "Type0 is a large type, not an inhabitant of Type0",
    "02-false-refl.rkt": "type mismatch",
    "03-private-marker.rkt": "private proof introduction",
    "04-large-refl.rkt": "Type0 is a large type, not an inhabitant of Type0",
    "05-opaque.rkt": "type mismatch",
    "06-opaque-J.rkt": "type mismatch",
    "07-no-eta.rkt": "type mismatch",
    "08-no-thunk.rkt": "type mismatch",
    "09-pack-synth.rkt": "pack needs a Sigma type to check against",
    "10-list-tail.rkt": "type mismatch",
    "11-large-record.rkt": "large type is not an inhabitant of Type0",
    "12-type-name.rkt": "#:type-name Type",
    "13-wrong-proof.rkt": "type mismatch",
    "14-motive-limit.rkt": "expected result not syntactically available",
    "15-schema-export.rkt": "provided identifier is not defined or required",
    "16-untyped-definition-limit.rkt": "expected record or annotated definition",
    "17-struct-limit.rkt": "expected record or annotated definition",
    "18-unit-eta.rkt": "type mismatch",
    "19-large-math.rkt": "Type0 is a large type, not an inhabitant of Type0",
    "20-pair-unit-type.rkt": "type mismatch",
}

with tempfile.TemporaryDirectory(prefix="prepie-tutorial-stage1-") as td:
    tmp = Path(td)
    (tmp/"pre-pie").symlink_to(ROOT, target_is_directory=True)
    env = os.environ | {
        "PLTCOLLECTS": str(tmp) + os.pathsep,
        "PREPIE_PRINT_EXPANSION": "1" if ARGS.recheck else "0",
        "PREPIE_VERIFY_SOURCE": "1" if ARGS.recheck else "0",
    }

    def run(module):
        return subprocess.run([RACKET, str(module)], cwd=ROOT, env=env,
                              capture_output=True, text=True, timeout=240)

    tasks = [(str(p.relative_to(ROOT)), p) for p in POS]
    snippets = re.findall(r"```racket\n(#lang pre-pie\n.*?)```",
                          (HERE/"README.md").read_text(encoding="utf-8"), flags=re.S)
    assert len(snippets) == 3, "review the README standalone examples"
    for i, source in enumerate(snippets, 1):
        module = tmp/f"README-standalone-{i}.rkt"
        module.write_text(source, encoding="utf-8")
        tasks.append((module.name, module))
    for rel, module in tasks:
        r = run(module)
        assert r.returncode == 0, (rel, r.stdout, r.stderr)
        if ARGS.recheck:
            # Each checked closure has one independent receipt before its
            # original checked-source trace. No source-only pass qualifies.
            checks = r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")
            traces = r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
            assert checks == traces and checks > 0, (rel, checks, traces)
            assert r.stdout.count("PREPIE_CHECKED_SOURCE_END\n") == traces, rel
        print("PASS", rel, flush=True)
    for rel, expected in NEG.items():
        r = run(HERE/"examples/negative"/rel)
        if ARGS.record_schema_candidate and rel == "15-schema-export.rkt":
            # Preserve the old tutorial fixture and its default expectation.
            # This explicit candidate mode checks the newly accepted source,
            # rather than silently skipping or rewriting the frozen negative.
            assert expected == "provided identifier is not defined or required"
            assert r.returncode == 0 and not r.stderr, (rel, r.stdout, r.stderr)
            if ARGS.recheck:
                traces = r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
                assert traces > 0 and r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n") == traces
                assert r.stdout.count("PREPIE_CHECKED_SOURCE_END\n") == traces
            print("PASS candidate delta: 15-schema-export.rkt (old rejection becomes acceptance)", flush=True)
            continue
        assert r.returncode != 0 and expected in r.stderr, (rel, r.stdout, r.stderr)
        assert "budget exhausted" not in r.stderr, r.stderr
        assert re.search(re.escape(rel) + r":\d+:\d+:", r.stderr), r.stderr
        print("PASS negative/" + rel + " [" + expected + "; source location]", flush=True)

transition_count = int(ARGS.record_schema_candidate)
print(f"{len(POS)} positive modules + {len(snippets)} README modules + {len(NEG)-transition_count} negative"
      + (f" + {transition_count} explicit research delta" if transition_count else "")
      + f" = {len(POS)+len(snippets)+len(NEG)} instantiation checks passed"
      + ("; source and independent verifier (all checked closures)" if ARGS.recheck else "; source check"),
      flush=True)
