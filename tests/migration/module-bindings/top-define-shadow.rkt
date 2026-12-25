#lang pre-pie
(require (only-in pre-pie/base [define def]))
(def define : U Word)
(def (id [x : define]) : define x)
