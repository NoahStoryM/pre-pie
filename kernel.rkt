#lang racket/base
(require "private/checked-core.rkt"
         "private/normalize.rkt")
;; The public verification boundary exports no checked-handle constructors.
;; Ordinary raw witness forms are internal to the elaboration protocol.
(provide verify-signature verify-term
         verified? checked-term? checked-term-term checked-term-type checked-term-normal-form
         (struct-out exn:fail:core) (struct-out exn:fail:budget))
