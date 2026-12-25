#!/usr/bin/env python3
"""Replay isolated candidate fixtures; RACKET points to a compatible executable."""
from pathlib import Path
import os
import subprocess
import tempfile
ROOT = Path(__file__).resolve().parents[2]
FIXTURES = Path(__file__).resolve().parent
CASES = {
    "client": None, "math-client": None, "phase": None,
    "duplicate": None, "hygiene": None, "unused-host": None,
    "authentic-alias": None,
    "bad-forward": "unbound mathematical name",
    "bad-phase": "unbound mathematical name",
    "bad-host": "not a checked term",
    "bad-opaque": "type mismatch",
    "bad-transparent": "type mismatch",
    "bad-conflict": "identifier already",
    "bad-excluded": "unbound mathematical name",
}
def blocks(s):
    return [x.split("PREPIE_CHECKED_SOURCE_END")[0] for x in s.split("PREPIE_CHECKED_SOURCE_BEGIN")[1:]]
with tempfile.TemporaryDirectory() as t:
    (Path(t) / "pre-pie").symlink_to(ROOT, target_is_directory=True)
    env = dict(os.environ, PLTCOLLECTS=t + os.pathsep,
               PREPIE_VERIFY_SOURCE="1", PREPIE_PRINT_EXPANSION="1")
    for case, error in CASES.items():
        result = subprocess.run([os.environ.get("RACKET", "racket"), str(FIXTURES / (case + ".rkt"))],
                                cwd=ROOT, env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        s = result.stdout
        if error:
            assert result.returncode != 0 and error in s, (case, result.returncode, s)
        else:
            assert result.returncode == 0 and "PREPIE_INDEPENDENT_SOURCE_VERIFIED" in s, (case, s)
            if case == "client":
                # Hidden, id, private, refl and three local declarations.
                assert blocks(s)[-1].count("\n(: ") == 7, (case, blocks(s)[-1])
            if case == "math-client":
                # Structural demand closure: refl, sym plus two local declarations.
                assert blocks(s)[-1].count("\n(: ") == 4, (case, blocks(s)[-1])
        print(f"{case}: {'accepted + independently verified' if error is None else 'rejected as expected'}")
