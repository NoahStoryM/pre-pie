#lang pre-pie
(require "field-macro.rkt")
(provide Outer outer outer-inner Empty empty)
(record inner ([a : (field-type)]) #:type-name Inner)
(record outer ([inner : Inner] [law : (= Word (inner-a inner) (inner-a inner))]) #:type-name Outer)
(record empty () #:type-name Empty)
(provide (rename-out [inner private-inner]))
