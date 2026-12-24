#lang racket/base
(require "../../../main.rkt" racket/cmdline)
(define (measure file)
  (define (run n)
    (with-handlers ([exn:fail:budget? (lambda (_) #f)])
      (call-with-input-file file (lambda (in) (read-program in file #:budget n)))))
  (define hi0 100000000)
  (define r (run hi0))
  (unless r (error 'threshold "no judgment at 100M"))
  (define n
    (let loop ([lo 0] [hi hi0])
      (if (= (add1 lo) hi) hi
          (let ([mid (quotient (+ lo hi) 2)])
            (if (run mid) (loop lo mid) (loop mid hi))))))
  (unless (and (not (run (sub1 n))) (run n)) (error 'threshold "inconsistent"))
  (define-values (rs cpu wall gc) (time-apply (lambda () (run hi0)) '()))
  (printf "~a declarations ~a ticks ~a CPU ~ams wall ~ams GC ~ams\n"
          file (length (program-declarations r)) n cpu wall gc))
(command-line #:args files (for ([f files]) (measure f)))
