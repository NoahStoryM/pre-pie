#lang pre-pie
(require (rename-in "sealed.rkt" [published via-facade] [published-cell shared-cell]
                    [published-make make-in-facade] [published-read read-in-facade]))
(provide via-facade shared-cell make-in-facade read-in-facade)
