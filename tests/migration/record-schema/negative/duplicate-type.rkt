#lang pre-pie
(require (only-in "../provider.rkt" CellAPI))
(record c ([v : Word]) #:type-name CellAPI)
