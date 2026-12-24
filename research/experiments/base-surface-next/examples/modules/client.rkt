#lang pre-pie
(require (rename-in "../records.rkt" [marked construct] [marked-x project]))
(imports construct project marked-A marked-proof token-A token-x token-proof)
; Repeated structural shape has a different constructor/type label,
; but imported ordinary functions can be applied to it.
(record another ([T : U] [v : T] [e : (= T v v)]) #:type-name Other)
(: from-client (-> Word Other))
(define (from-client x) (construct Word x (refl Word x)))
(: to-client (Pi ([p : Other]) (marked-A p)))
(define (to-client p) (project p))
(: test (Pi ([x : Word]) (= Word (to-client (from-client x)) x)))
(define (test x) (refl Word x))
(: imported-proof (= token-A token-x token-x))
(define imported-proof token-proof)
