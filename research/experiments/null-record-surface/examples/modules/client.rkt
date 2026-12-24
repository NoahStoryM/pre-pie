#lang pre-pie
(require (rename-in "provider.rkt" [CellType Imported] [make-cell new] [cell-value value]))
(imports Imported new value)
; Independent schemas with identical shape are intentionally structural.
; The local field name is different; it is not a nominal identity.
(record Other ([different : Word]))
(: to-other (-> Imported (Record Other)))
(define (to-other c) c)
(: two-views (Pi ([x : Word]) (Id Word (get Other (to-other (new x)) different) (value (new x)))))
(define (two-views x) (refl Word x))
