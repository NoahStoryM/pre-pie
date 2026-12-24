#!/bin/sh
# Run from repository root with Racket 9.3 on PATH.
set -eu
d=research/experiments/checked-core/evidence
raco test "$d/smoke.rkt"
racket "$d/file-check.rkt" --budget 10000000 \
  examples/four.pp examples/pairs.pp examples/identity.pp \
  research/experiments/refine/subset.pp research/experiments/executable/classifier.pp \
  research/experiments/coarsen/prop-bundles.pp research/experiments/coarsen/split-classifier.pp \
  research/experiments/ctp/category.pp research/experiments/product-layout/layout.pp \
  research/experiments/truncation/trunc-interface.pp \
  "$d/substituted-refl.pp" "$d/substituted-refl-annotated.pp" "$d/sigma-substituted-refl.pp"
# Separate command for assembled field examples (known performance boundary):
# racket "$d/assembled-check.rkt"
