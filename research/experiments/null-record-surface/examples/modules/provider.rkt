#lang pre-pie
(record Cell ([x : Word]))
(: CellType U)
(define CellType (Record Cell))
(: make-cell (-> Word CellType))
(define (make-cell x) (make-record Cell x))
(: cell-value (-> CellType Word))
(define (cell-value c) (with-record Cell c ([x v]) v))
(provide CellType make-cell cell-value)
