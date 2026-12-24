"""Instantiate real modules, verify diagnostics and replay checked-source traces."""
from pathlib import Path
import os, sys, subprocess, tempfile, time, re

HERE = Path(__file__).resolve().parent
ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parents[2]
RACKET = os.environ.get("RACKET", "racket")
EVIDENCE = os.environ.get("PREPIE_EVIDENCE_CHECK")
ENV = os.environ | {"PLTCOLLECTS": str(HERE) + os.pathsep,
                    "PREPIE_PRINT_EXPANSION": "1"}
CASES = {
    "quickstart.rkt":None, "laws.rkt":None, "hygiene.rkt":None, "independent.rkt":None, "large-auto.rkt":None,
    "modules/client.rkt":None, "ctp/endomorphisms.rkt":None, "ctp/client.rkt":None,
    "negative/constructor-arity.rkt":"constructor arity",
    "negative/duplicate-field.rkt":"missing, unknown, or duplicate pattern field",
    "negative/missing-field.rkt":"missing, unknown, or duplicate pattern field",
    "negative/eta.rkt":"type mismatch",
    "negative/large-record.rkt":"large type is not an inhabitant of U",
    "negative/not-defeq.rkt":"type mismatch",
    "negative/opaque-eta.rkt":"type mismatch",
    "negative/wrong-field.rkt":"type mismatch",
    "negative/wrong-order-dependency.rkt":"unbound mathematical name",
    "negative/schema-export.rkt":"provided identifier is not defined or required",
    "negative/dependent-large-wrong.rkt":"type mismatch",
    "negative/zero-dependent-wrong.rkt":"type mismatch",
    "negative/missing-expected.rkt":"expected result not syntactically available",
}
with tempfile.TemporaryDirectory(prefix="prepie-null-record-") as tmp:
    for rel, diagnostic in CASES.items():
        start = time.monotonic()
        r = subprocess.run([RACKET, str(HERE / "examples" / rel)], cwd=ROOT,
                           env=ENV, capture_output=True, text=True, timeout=180)
        if diagnostic is None:
            assert r.returncode == 0, r.stderr
            blocks = re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",
                                r.stdout, flags=re.S)
            assert blocks, rel
            pp = Path(tmp)/rel.replace("/", "-").replace(".rkt", ".pp")
            pp.write_text(blocks[-1])
            if EVIDENCE:
                e = subprocess.run([RACKET, EVIDENCE, "--budget", "100000000",
                                    "--no-prefix-rechecks", str(pp)], cwd=ROOT,
                                   capture_output=True, text=True, timeout=180)
                assert e.returncode == 0, e.stdout + e.stderr
                assert "independent signature pass" in e.stdout, e.stdout
                print(e.stdout.strip().replace(str(pp), rel), flush=True)
        else:
            assert r.returncode != 0 and diagnostic in r.stderr, (rel, r.stderr)
            assert "budget exhausted" not in r.stderr, (rel, r.stderr)
        print(f"PASS {rel} {time.monotonic()-start:.3f}s" +
              (f" [{diagnostic}]" if diagnostic else ""), flush=True)
print(f"{len(CASES)} module-instantiation tests passed"
      + ("; positive serialized closures independently rechecked" if EVIDENCE
         else "; independent replay not requested"), flush=True)
