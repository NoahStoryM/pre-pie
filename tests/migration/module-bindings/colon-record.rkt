#lang pre-pie
(require (only-in pre-pie/base [: sep]))
(record cell ([v sep Word]) #:type-name Cell)
(define (choose [p sep Cell]) sep Word
  (match p sep Word [(cell x) x]))
(define (choose2 [p sep Cell]) sep Word
  (with-record Cell p ([v x]) sep Word x))
(define f (λ ([x sep Word]) sep Word x))
