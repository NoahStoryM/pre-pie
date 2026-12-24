; Append to path-category.pp; must reject incorrect order of differently indexed arrows.
(: wrong (Pi ((X : U) (a : X) (b : X) (c : X) (f : (Id X a b)) (g : (Id X b c))) (Id X a c)))
(define (wrong X a b c f g) (pcomp X a b c f g))
