#lang pre-pie
(require (rename-in "provider.rkt" [A Hidden] [id renamed]))
(provide Hidden renamed secret via-private)
