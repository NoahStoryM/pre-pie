"""Run isolated surfaces with actual instantiation and expected diagnostics."""
from pathlib import Path
import os
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parents[2]
COLLECTION = ROOT / "research/experiments/pre-pie-surface"
assert (COLLECTION / "pre-pie/lang/reader.rkt").is_file(), str(COLLECTION)
env = os.environ | {"PLTCOLLECTS": str(COLLECTION) + os.pathsep}
racket = os.environ.get("RACKET", "racket")
cases = {
    "quickstart.rkt": None,
    "indexed.rkt": None,
    "negative/indexed-wrong-body.rkt": "type mismatch",
    "shared-records.rkt": None,
    "associative.rkt": None,
    "client.rkt": None,
    "negative/large-as-small.rkt": "large type is not an inhabitant of U",
    "negative/builtin-three-fields.rkt": "split-record currently requires two fields",
    "negative/schema-export.rkt": "provided identifier is not defined or required",
    "negative/eta-is-not-beta.rkt": "type mismatch",
    "negative/wrong-law.rkt": "type mismatch",
    "negative/macro-wrong-body.rkt": "type mismatch",
}
for path, diagnostic in cases.items():
    start = time.monotonic()
    result = subprocess.run([racket, str(HERE / path)], cwd=ROOT, env=env,
                            capture_output=True, text=True, timeout=120)
    elapsed = time.monotonic() - start
    if diagnostic is None:
        assert result.returncode == 0, f"{path}\n{result.stderr}"
    else:
        assert result.returncode != 0 and diagnostic in result.stderr, (
            f"{path}: wanted {diagnostic!r}\n{result.stderr}")
        assert "budget exhausted" not in result.stderr, result.stderr
    print(f"PASS {path} {elapsed:.3f}s" +
          (f" [{diagnostic}]" if diagnostic else ""))
print(f"{len(cases)} module-instantiation checks passed")
