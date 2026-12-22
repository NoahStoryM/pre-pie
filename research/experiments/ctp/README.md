# Checked ctp probe

```sh
racket main.rkt research/experiments/ctp/category.pp
raco test research/experiments/ctp/check.rkt
```

Only ordinary Pre-Pie terms. The generic theorems quantify over explicit
category and functor law witnesses. The concrete one-object endomorphism
category and concrete functors supply such witnesses; noncommuting arrows
on pairs check composition orientation. The failed refl in the negative
test is corroborated by the finite Word={0,1} model, not used to infer
general internal inequality. This is not a closed formalization of Setoid
as an all-small category or a higher categorical library.
