#!/bin/sh
set -eu
d=research/experiments/checked-core/sharing
e=research/experiments/checked-core/evidence
raco test "$d/smoke.rkt"
racket "$d/compare.rkt" --budget 10000000 --compare-coarse \
  examples/four.pp examples/pairs.pp examples/identity.pp \
  research/experiments/refine/subset.pp research/experiments/executable/classifier.pp \
  research/experiments/coarsen/prop-bundles.pp research/experiments/coarsen/split-classifier.pp \
  research/experiments/ctp/category.pp research/experiments/product-layout/layout.pp \
  research/experiments/truncation/trunc-interface.pp \
  "$e/substituted-refl.pp" "$e/substituted-refl-annotated.pp" "$e/sigma-substituted-refl.pp"
