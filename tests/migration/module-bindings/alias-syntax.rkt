#lang pre-pie
(require (only-in pre-pie/base [Pi Q] [lambda L] [Word W]
                    [define def] [ann note] [Sigma S] [pack make] [split unpack]))
(def id (L ([a : W]) : W a))
(def f : (Q ([a : W]) W) (L (a) (id a)))
(def g : (Q ([a : W]) (S ([b : W]) W)) (L (a) (make a a)))
(def h : (Q ([a : W]) W) (L (a) (unpack (g a) (z W) ((x y) x))))
(def k (note (L (a) (id a)) (Q ([a : W]) W)))
