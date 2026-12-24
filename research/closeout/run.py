"""Explicit research replay modes; logs belong outside the immutable inputs."""
from pathlib import Path
import argparse
import os
import re
import subprocess
import time
import json

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXP = ROOT / "research/experiments"
COARSE = EXP / "checked-core/evidence/file-check.rkt"
PRECISE = EXP / "checked-core/sharing/compare.rkt"
RACKET = os.getenv("RACKET", "racket")
RACO = os.getenv("RACO", "raco")
# Keep the original runners as the authority for their individual diagnoses.
MODES = ("core", "math", "evidence", "surface", "perf", "profile", "docs")
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("mode", choices=(*MODES, "all"))
parser.add_argument("--out", required=True, type=Path,
                    help="new log directory; refuses overwrite")
parser.add_argument("--expect-commit", help="optional exact input HEAD")
args = parser.parse_args()
out = args.out.resolve()
if out.exists():
    parser.error("choose a new output directory")
out.mkdir(parents=True)
head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
tree = subprocess.check_output(["git", "rev-parse", "HEAD^{tree}"], cwd=ROOT, text=True).strip()
if args.expect_commit and head != args.expect_commit:
    parser.error(f"expected input {args.expect_commit}, got {head}")
version = subprocess.check_output([RACKET, "--version"], cwd=ROOT, text=True).strip()
if not re.search(r"\bv9\.3\b", version):
    parser.error(f"expected Racket 9.3, got {version}")
results = []
print(f"input HEAD {head} tree {tree} | {version}", flush=True)
def save():
    (out / "receipt.json").write_text(json.dumps(
        {"head": head, "tree": tree, "racket": version, "mode": args.mode,
         "steps": results}, indent=2, ensure_ascii=False) + "\n")
def run(label, cmd, *, markers=(), expected="success", extra_env=None, timeout=240, trace_expected=None):
    start = time.monotonic()
    log = out / (label + ".log")
    env = os.environ.copy()
    for key in ("PREPIE_EVIDENCE_CHECK", "PREPIE_PRECISE_CHECK",
                "PREPIE_PRINT_EXPANSION", "PLTCOLLECTS"):
        env.pop(key, None)
    env.update(extra_env or {})
    # All commands operate on the selected same checkout. Leave individual
    # source files unchanged; runner output uses a new log directory.
    timed_out = False
    with log.open("w") as f:
        try:
            result = subprocess.run(list(map(str, cmd)), cwd=ROOT, stdout=f,
                                    stderr=subprocess.STDOUT, env=env, timeout=timeout)
            code = result.returncode
        except subprocess.TimeoutExpired:
            timed_out = True
            code = None
    txt = log.read_text(errors="replace")
    correct_exit = not timed_out and (code == 0 if expected == "success" else code != 0)
    ok = correct_exit and all(marker in txt for marker in markers)
    if trace_expected:
        coarse = [int(n) for n in re.findall(r"\bPASS (\d+) declarations stock=", txt)]
        precise = [int(n) for n in re.findall(r"\bPASS (\d+) precise declarations;", txt)]
        ok = ok and coarse == precise and (len(coarse), sum(coarse)) == trace_expected
        print(f"TRACE {label}: {len(coarse)}/{len(precise)} closures, "
              f"{sum(coarse)}/{sum(precise)} declarations", flush=True)
    elapsed = round(time.monotonic() - start, 3)
    results.append({"label": label, "exit": code, "expected": expected,
                    "accepted": ok, "timed_out": timed_out, "seconds": elapsed, "log": log.name,
                    **({"trace_expected":trace_expected,"coarse_declarations":coarse,
                        "precise_declarations":precise} if trace_expected else {})})
    save()
    print(f"{'PASS' if ok else 'FAIL'} {label} | exit {code} | {elapsed}s | {expected}",
          flush=True)
    if not ok:
        raise SystemExit(f"unexpected result; see {log.name}")
def racket(label, path, *rest, **kwargs):
    run(label, [RACKET, EXP / path, *rest], **kwargs)
def raco(label, path, **kwargs):
    run(label, [RACO, "test", ROOT / path], **kwargs)
def python(label, path, *rest, **kwargs):
    run(label, ["python3", EXP / path, *rest], **kwargs)
def core():
    raco("core-156", "tests/core-test.rkt", markers=("156 tests passed",))
    run("cli", ["bash", "tests/cli.sh"])
def math():
    raco("audit-49", "research/experiments/architecture-audit-49/check.rkt",
         markers=("10 tests passed",))
    raco("ctp-54", "research/experiments/ctp-constructors/check.rkt", markers=("7 tests passed",))
    racket("ctp-54-independent", "ctp-constructors/independent-check.rkt")
    racket("record-sharing-56", "record-sharing/check.rkt",
           markers=("stock-bundled-original: no-judgment", "stock-concrete-observations: 104"),
           timeout=240)
def evidence():
    racket("checked-core-53", "checked-core/check.rkt", markers=("TOTAL 46",))
    racket("checked-core-53-independent", "checked-core/independent-check.rkt",
           markers=("INDEPENDENT-TOTAL 30",))
    run("evidence-55-regression", ["sh", EXP / "checked-core/evidence/run-regression.sh"],
        markers=("52 tests passed", "sigma-substituted-refl.pp", "PASS 2 declarations"))
    racket("evidence-55-assembled", "checked-core/evidence/assembled-check.rkt",
           expected="expected no-judgment",
           markers=("PASS 43 declarations", "PASS 54 declarations",
                    "record-expanded: stock/export pass (53 declarations)",
                    "normalization budget exhausted (no judgment)"))
    run("precise-58-regression", ["sh", EXP / "checked-core/sharing/run-regression.sh"],
        markers=("33 tests passed", "sigma-substituted-refl.pp", "PASS 2 precise declarations"))
    racket("precise-58-assembled", "checked-core/sharing/assembled.rkt",
           markers=("coarse verify: no judgment", "PASS 53 precise declarations"))
def surface():
    raco("old-surface", "research/experiments/pre-pie-surface/check.rkt")
    python("base-sharing-56", "base-sharing/check.py", ROOT)
    python("uniform-baseline-59", "uniform-record-baseline/check.py", ROOT, ROOT,
           markers=("16 baseline entrypoint checks passed", "PASS 17 declarations"))
    # #59 runner has one input slot and demands #55's output marker. The
    # adapter invokes both #55 and #58 without replacing old tests.
    python("null-surface-59-both", "null-record-surface/check.py", ROOT,
           extra_env={"PREPIE_EVIDENCE_CHECK": str(HERE / "replay-both.rkt")},
           markers=("21 module-instantiation tests passed", "independent signature pass",
                    "precise verify pass"), timeout=360, trace_expected=(8,167))
    racket("typed-base-61-source", "checked-core/sharing/compare.rkt",
           "--budget", "100000000", "--compare-coarse", EXP / "typed-base-math/ordinary.pp",
           EXP / "typed-base-math/ctp-finite.pp", markers=("PASS 30 precise declarations",))
    racket("typed-base-61-scoped", "typed-base-math/scoped-equality.rkt",
           ROOT, EXP / "typed-base-math/ordinary.pp")
    python("typed-base-61-negatives", "typed-base-math/check-negative.py", ROOT,
           markers=("8 ordinary typing negatives passed",))
    python("base-surface-61-both", "base-surface-next/check.py", ROOT,
           extra_env={"PREPIE_EVIDENCE_CHECK": str(COARSE),
                      "PREPIE_PRECISE_CHECK": str(PRECISE)},
           markers=("9 positive + 31 negative = 40 actual module-instantiation tests passed",
                    "#55 trace recheck", "#58 precise trace recheck"), timeout=480, trace_expected=(9,251))
def perf():
    run("pinned-budgets", [RACKET, HERE / "check-pins.rkt"],
        markers=("31542479 no-judgment / 31542480 pass",
                 "41558083 no-judgment / 41558084 pass",
                 "coarse at 100000000: no-judgment"), timeout=300)
    racket("record-prefix-55-HOLD", "checked-core/evidence/record-budget-check.rkt",
           markers=("prefix 48 ends Fdemo: pass", "prefix 49 ends Tdemo: no-judgment"),
           timeout=240)
def profile():
    # Potentially long/host-dependent observations, intentionally separate
    # from mandatory closeout. Existing benchmark runners retain own inputs.
    racket("null-tail-measure", "null-tail/measure.rkt", timeout=600)
    racket("record-representation-cost", "uniform-record-baseline/representation-cost.rkt",
           ROOT, timeout=240)
    python("null-surface-profile", "null-record-surface/profile.py", ROOT, timeout=240)
def docs():
    run("tutorial-base-candidate", ["python3", ROOT / "docs/tutorial-zh-base-candidate/run.py", "--recheck"],
        markers=("9 positive modules + 2 README modules + 17 negative = 28 instantiation checks passed",
                 "#55 and #58 independent trace replay"), timeout=480)
    run("questions-candidate", ["python3", ROOT / "docs/questions-zh/examples/check.py"],
        timeout=300)
if args.mode == "all":
    for step in (core, math, evidence, surface, perf):
        step()
else:
    globals()[args.mode]()
save()
print(f"COMPLETE {args.mode}: {len(results)} verified steps; receipt {out.name}/receipt.json",
      flush=True)
