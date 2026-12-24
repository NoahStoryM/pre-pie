"""Check the immutable input trees and additions, without writing Git state."""
import argparse
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MASTER = "397a83b9d241b3708985aefd8dea93778f088b66"
TIPS = {"checked-58": "d74fd51844f634db607ad3d5774dedf51ff7db4a",
        "base-61": "eb69925fbc6a696d1b122347e3a7a3ace1b2d298"}
MERGE = "07ec0ce2d59c764753ff39fae72e452433a2faf1"
BASELINES = {
    "research/minimal-core-baseline":"246f4e5124a6722348b2f72a02e00105ddb545ce",
    "research/sigma-baseline":"e450c257c9e06fd032abce3f2fc1ef044c82139a",
    "research/id-baseline":"3672fb4778adb7881437941233aeea602fad1804",
    "research/source-once-baseline":"3c353eaa219d2bc0272ded9c345d375704030de7",
    "research/product-layout-baseline":"088ae2da4ded56276db261b53ef7a8e6b0402826",
    "research/records-interfaces-baseline":"db12e723d4e56a4ffa3c2efce0310b69c0b42222",
    "research/surface-refl-baseline":MASTER,
}
def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)
def tree(ref):
    result = {}
    for row in git("ls-tree", "-r", "-z", ref).split(b"\0"):
        if row:
            info, path = row.split(b"\t", 1)
            result[path] = info
    return result
def ancestor(a, b):
    subprocess.run(["git", "merge-base", "--is-ancestor", a, b], cwd=ROOT, check=True)
p = argparse.ArgumentParser(description=__doc__)
p.add_argument("ref", nargs="?", default="HEAD")
a = p.parse_args()
h = git("rev-parse", a.ref).decode().strip()
base, merged = tree(MASTER), tree(h)
ancestor(MERGE, h)
for path, info in base.items():
    assert merged.get(path) == info, f"frozen file changed: {path!r}"
print(f"PASS {len(base)} frozen master paths exact Git mode/blob")
union = set()
for label, ref in TIPS.items():
    ancestor(ref, h)
    t = tree(ref)
    paths = set(t)-set(base)
    assert not (paths & union)
    for path in paths:
        assert path.startswith(b"research/") and merged.get(path) == t[path]
    union |= paths
    print(f"PASS {label}: {len(paths)} exact research paths at {ref}")
assert len(union) == 172
extras = set(merged) - set(base) - union
allowed = (b"research/closeout/", b"docs/tutorial-zh-base-candidate/", b"docs/questions-zh/")
assert all(p.startswith(allowed) for p in extras)
print(f"PASS 172 research inputs, {len(extras)} additional closeout/docs-candidate paths")
for prefix in allowed:
    print(f"  {prefix.decode()}: {sum(path.startswith(prefix) for path in extras)}")
for label, ref in BASELINES.items():
    ancestor(ref, h)
    print(f"PASS historical commit is ancestor: {label} {ref}")
print(f"PASS tested ref {h}; remote reference locations need a separate live read")
