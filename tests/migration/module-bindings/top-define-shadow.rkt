#lang pre-pie
(require (only-in pre-pie/base [define def]))
(def define : Type0 Word)
(def (id [x : define]) : define x)
