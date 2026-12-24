(: id-at-path
  (Pi ([p : (Id U Word Word)])
    (-> (-> (J p (y q U) Word) (J p (y q U) Word))
        (-> (J p (y q U) Word) (J p (y q U) Word)))))
(define (id-at-path p f) f)
(: id-word (-> Word Word))
(define id-word (id-at-path refl (lambda (x) x)))
