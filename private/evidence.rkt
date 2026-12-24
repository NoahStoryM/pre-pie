#lang racket/base
;; Raw witness data — never a proof of well-typedness.
(provide (struct-out Ann) (struct-out Decl))
(struct Ann (term type) #:transparent)
(struct Decl (id name type body transparent?) #:transparent)
