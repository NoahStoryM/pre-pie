#lang pre-pie
(provide (rename-out [cons* factory] [list* telescope]))
(define-opaque Carrier : U Word)
(define carrier-id : (-> Carrier Carrier) (λ (x) x))
(provide Carrier carrier-id (rename-out [carrier-id alias-id]))
