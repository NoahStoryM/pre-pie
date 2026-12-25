"""Integrated Record schema + local versioning, actual collection, two modes."""
from pathlib import Path
import os, re, subprocess, tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RACKET = os.environ.get("RACKET", "racket")
POS = ("positive", "type-only", "equivalent")
NEG = {
    "owner-reject": "set! target must be a named local definition earlier in this body",
    "seen-reject": "duplicate local definition in the same body block",
    "opaque-reject": "type mismatch",
}
with tempfile.TemporaryDirectory(prefix="prepie-schema-ssa-") as td:
    mount = Path(td)
    (mount / "pre-pie").symlink_to(ROOT, target_is_directory=True)
    env = os.environ | {"PLTCOLLECTS": str(mount) + os.pathsep,
                        "PREPIE_PRINT_EXPANSION": "1"}
    traces = {}
    for mode in (0, 1):
        for name in (*POS, *NEG):
            f = HERE / (name + ".rkt")
            p = subprocess.run([RACKET, str(f)], cwd=ROOT,
                               env=env | {"PREPIE_VERIFY_SOURCE": str(mode)},
                               capture_output=True, text=True, timeout=300)
            if name in NEG:
                assert p.returncode and NEG[name] in p.stderr, (name, p.stderr)
                assert re.search(re.escape(f.name) + r":\d+:\d+:", p.stderr)
                assert "budget exhausted" not in p.stderr and "contract violation" not in p.stderr
                print(name, mode, "REJECT", flush=True)
            else:
                assert p.returncode == 0 and not p.stderr, (name, p.stderr)
                blocks = re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n", p.stdout, re.S)
                assert blocks and p.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n") == len(blocks) * mode
                traces[name, mode] = blocks[-1]
                print(name, mode, "PASS", flush=True)
    for name in POS:
        assert traces[name, 0] == traces[name, 1]
    trace = mount / "equivalent.pp"
    trace.write_text(traces["equivalent", 1])
    p = subprocess.run([RACKET, str(HERE / "compare.rkt"), str(trace)], cwd=ROOT,
                       capture_output=True, text=True, timeout=300)
    assert p.returncode == 0 and not p.stderr, (p.stdout, p.stderr)
    print(p.stdout, end="")
    print("PASS integrated Record/SSA: 12 dual-mode, one exact scoped Core pair")
