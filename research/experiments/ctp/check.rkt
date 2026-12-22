#lang racket/base
(require rackunit racket/file racket/runtime-path "../../../main.rkt")
(define-runtime-path fixture "category.pp")
(module+ test
  (define src (file->string fixture))
  (define checked (read-program (open-input-string src)))
  (for ([decl '(HomAct HomRespect HomIdentity HomComposition
                ExtractNaturality DiagonalLeft DiagonalRight IdentityDiagonal
                EndCategory EndConstantFunctor FlipDiagonalCalculation)])
    (check-not-false (memq decl (program-declarations checked))))
  ;; These reject a particular attempted proof and the proposed small universe
  ;; placement. The absence of a refl proof is not itself a proof of negation.
  (define (bad extra)
    (read-program (open-input-string (string-append src "\n" extra))))
  (check-exn #rx"refl requires definitionally equal endpoints"
             (lambda () (bad
#<<BAD
(: FalseNaturality
  (Pi ([a : Word] [b : Word])
    (Id TwoWord (flip (dup-left (pack a b))) (dup-left (flip (pack a b))))))
(define (FalseNaturality a b) refl)
BAD
)))
  (check-exn #rx"large type is not an inhabitant of U"
             (lambda () (bad
#<<BAD
(: TooSmall U)
(define TooSmall (Sigma ([A : U]) A))
BAD
))))
