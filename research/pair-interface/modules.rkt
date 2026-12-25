#lang racket/base
;; Three independent module boundaries, including rename/re-export.
(module provider "../../base.rkt"
  (provide (rename-out [cons* factory] [car* fst] [cdr* snd] [cons mk] [car l] [cdr r]))
  (define token : Null null))
(module relay "../../base.rkt"
  (require (submod ".." provider))
  (provide (rename-out [factory f2] [fst fst2] [snd snd2] [mk mk2] [l l2] [r r2]))
  (define token : Null null))
(module client "../../base.rkt"
  (require (rename-in (submod ".." relay) [f2 f] [fst2 one] [snd2 two] [mk2 make] [l2 left] [r2 right]))
  (imports f one two make left right)
  (define (mk-part [a : Word]) : (Π ([F : (-> Word U)] [b : (F a)]) (Σ ([t : Word]) (F t))) ((f Word) a))
  (define (ho [g : (-> (Pair Word Word) Word)] [x : Word]) : Word (g (make Word x Word x)))
  (define (test [x : Word]) : (= Word (ho (left Word Word) x) (right Word Word (make Word x Word x))) (refl Word x))
  (define (test-d [a : Word] [F : (-> Word U)] [b : (F a)]) : (= (F a) (two Word F (f Word a F b)) b) (refl (F a) b))
  (define (test-f [a : Word] [F : (-> Word U)] [b : (F a)]) : (= Word (one Word F ((mk-part a) F b)) a) (refl Word a)))
(require (submod "." client))
