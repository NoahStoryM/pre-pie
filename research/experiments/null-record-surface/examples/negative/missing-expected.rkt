#lang pre-pie
(record One ([x : Word]))
; Mismatched binder names: bounded expected-result adapter intentionally
; refuses inference; explicit ordinary result annotation would work.
(: getx (Pi ([p : (Record One)]) Word))
(define (getx q) (with-record One q ([x v]) v))
