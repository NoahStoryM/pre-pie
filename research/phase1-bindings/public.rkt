#lang s-exp "../../base.rkt"
(require (rename-in "source.rkt" [opaque O] [id opaque-id]) (only-in "source.rkt" [z z2]))
(provide O opaque-id z2 hidden-call)
