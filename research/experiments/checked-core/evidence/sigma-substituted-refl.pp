(: pair-at-path
  (Sigma ([p : (Id U Word Word)])
    (-> (J p (y q U) Word) (J p (y q U) Word))))
(define pair-at-path (pack refl (lambda (x) x)))
(: second-at-path (-> Word Word))
(define second-at-path (cdr pair-at-path))
