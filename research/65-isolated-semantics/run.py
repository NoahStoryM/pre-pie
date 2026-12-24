#!/usr/bin/env python3
"""Research-only in-memory Base experiments, pinned to #66 6614d2ae.
No file or compiler mutation is performed. Only Python and stock Racket required.
"""
from pathlib import Path
import argparse
import hashlib
import json
import re
import subprocess

PIN = "6614d2aea1032180cda0204a5142ee9370fc7e30"
HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "cases.json").read_text(encoding="utf-8"))
DATA["patches"] = {p.stem: p.read_text(encoding="utf-8")
                   for p in (HERE / "patches").glob("*.patch")}
DATA["template"] = (HERE / "runner.rkt.txt").read_text(encoding="utf-8")

def git_blob_sha(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()

def apply_diff(original, patch):
    src = original.splitlines(keepends=True)
    out = []
    i = 0
    for line in patch.splitlines(keepends=True):
        if line.startswith(("@@ ",)):
            match = re.match(r"@@ -(\d+)(?:,\d+)? \+\d+(?:,\d+)? @@", line)
            assert match, line
            start = int(match.group(1)) - 1
            assert start >= i
            out += src[i:start]
            i = start
        elif line.startswith(("--- ", "+++ ")):
            continue
        elif line.startswith(" "):
            assert src[i] == line[1:], (i, src[i], line)
            out.append(src[i])
            i += 1
        elif line.startswith("-"):
            assert src[i] == line[1:], (i, src[i], line)
            i += 1
        elif line.startswith("+"):
            out.append(line[1:])
        else:
            raise AssertionError(line)
    return "".join(out + src[i:])

def rq(value):
    return json.dumps(str(value), ensure_ascii=False)

def source(root, override=None):
    for rel, expected in DATA["hashes"].items():
        raw = (root / rel).read_bytes()
        if rel == "private/surface.rkt" and override is not None:
            raw = override.encode("utf-8")
        elif rel == "private/surface.rkt" and git_blob_sha(raw) != expected:
            raw = subprocess.check_output(["git", "-C", str(root), "show", PIN + ":" + rel])
        assert git_blob_sha(raw) == expected, (rel, git_blob_sha(raw), expected)
        if rel == "private/surface.rkt":
            stock = raw.decode("utf-8")
    return stock

def batches():
    yield "common", "common", DATA["commonCases"]
    yield "extra", "common", DATA["extraCases"]
    for policy in ("full", "wild-shadow", "wild-ignore"):
        cases = []
        for c0 in DATA["shadowCases"]:
            c = c0.copy()
            if policy != "full" and c[0] in ("same-group", "same-group-domain", "pi-shadow"):
                c[1] = False
            if policy == "wild-ignore" and c[0] == "wild-reference":
                c[1] = False
            cases.append(c)
        yield policy, policy, cases
    for route, variant in ((1, "common"), (2, "route2"), (3, "route3")):
        yield "route" + str(route), variant, [[n, ok[route-1], b] for n,ok,b in DATA["routeCases"]]

def main(source_override=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, required=True,
                    help="pinned #66 checkout containing unchanged core; use --root .")
    ap.add_argument("--racket", default="racket")
    ap.add_argument("--batch", action="append")
    args = ap.parse_args()
    root = args.root.resolve()
    stock = source(root, source_override)
    common = apply_diff(stock, DATA["patches"]["common"])
    count = 0
    for name, variant, cases in batches():
        if args.batch and name not in args.batch:
            continue
        variant_src = common if variant == "common" else apply_diff(common, DATA["patches"][variant])
        assert variant_src.startswith("#lang racket/base\n")
        assert variant_src.count('"../elaborator.rkt"') == 1
        body = variant_src.removeprefix("#lang racket/base\n").replace(
            '"../elaborator.rkt"', '(file ' + rq(root / "elaborator.rkt") + ')')
        module = "(module pp-exp racket/base\n" + body + "\n)"
        testdefs = "\n".join("(list "+rq(c[0])+" "+("#t" if c[1] else "#f")+" "+rq(c[2])+
                             " "+("#t" if len(c)>3 and c[3] else "#f")+")" for c in cases)
        expr = DATA["template"].replace("__ROOT__", rq(root)).replace("__MODULE__", rq(module)).replace("__TESTCASES__", testdefs)
        if name == "extra":
            expr = expr.replace("(when (and valid accepted cmp?)",
                '(when (and valid accepted audit (member name \'("let-type-dependent" "let-unused" "dup-inner-binder" "capture-closure"))) (printf "TRACE ~a ~a\\n" name (last blocks)) (printf "CORE ~a ~s\\n" name (last (canon (last blocks))))) (when (and valid accepted cmp?)')
        print(f"## {name} ({len(cases)} cases x 2 modes)", flush=True)
        p = subprocess.run([args.racket, "-e", expr], capture_output=True, text=True, timeout=240)
        print(p.stdout, end="")
        if p.stderr:
            print(p.stderr, end="")
        if p.returncode or "TOTAL failures 0" not in p.stdout:
            raise SystemExit(f"FAIL {name}: exit {p.returncode}")
        count += len(cases) * 2
    assert count, "no experiment batch selected"
    print(f"PASS {count}/{count} behavior checks (overlap among batches intentional)")
    if args.batch is None:
        assert count == 228

if __name__ == "__main__":
    main()
