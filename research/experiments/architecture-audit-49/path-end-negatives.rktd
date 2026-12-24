(
 (bad-end "type mismatch"
  "(: bad-end (PathEndArr Selector TwoWord LeftSelector RightSelector))\n(define bad-end FlipLoop)")
 (bad-compose "type mismatch"
  "(: bad-compose (PathEndArr Selector TwoWord LeftSelector RightSelector))\n(define bad-compose (PathEndComp Selector TwoWord LeftSelector LeftSelector RightSelector FlipLoop DupLoop))")
 (bad-path-id "refl requires definitionally equal endpoints"
  "(: bad-path-id (Pi ([A : Selector] [B : Selector] [p : (Id Selector A B)] [q : (Id Selector A B)]) (Id (PathEndArr Selector TwoWord A B) (pack p flip) (pack q flip))))\n(define (bad-path-id A B p q) refl)")
 (fake "refl requires definitionally equal endpoints"
  "(: fake (Id Selector LeftSelector RightSelector))\n(define-opaque fake refl)")
 (bad-unused "type mismatch"
  "(: bad-unused (-> Word Word))\n(define bad-unused ((ann (lambda (ignored) (lambda (x) x)) (-> Word Word Word)) Word))")
)
