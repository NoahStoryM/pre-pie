# Independent schema/local interaction probes

The nine Racket files here are byte-identical to the independently reproduced Astra/Neon cross-review fixtures for the formal Record migration #89. Retain the relative provider module path; existing runner now includes only these eight additional positive/negative modules (two modes), with direct checked-source replay and source-cold compiled-provider/compiled-consumer checks for the private opaque field case. No rule changes.

The three schema-as-leading-expression diagnostic pairs distinguish local/imported schema identity, local signature continuation and native macro-generated final definition. In the integrated language the first diagnostic also names the new leading set! form. The opaque field case uses private carrier identity expressed via let/let*, and must remain opaque in clients. Its rejected case is not replaced by a new expectation. The source and provider artifact digests remain checked by the existing suite.
