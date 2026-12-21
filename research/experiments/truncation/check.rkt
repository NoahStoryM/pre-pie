#lang racket/base
(require rackunit racket/runtime-path "../../../main.rkt")
(define-runtime-path fixture "trunc-interface.pp")

(module+ test
  (define p (read-program-file fixture))
  (define api
    '([T : (-> U U)]
      [box : (Pi ([A : U]) (-> A (T A)))]
      [sq : (Pi ([A : U] [u : (T A)] [v : (T A)]) (Id (T A) u v))]
      [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))]))
  (define (sig extra result) (list 'Pi (append api extra) result))
  (define op-locals '([A : U] [h : (Prop A)] [a : A]))
  (define stuck '(lambda (T box sq rec A h a) (rec A A h (lambda (x) x) (box A a))))
  (define returned '(lambda (T box sq rec A h a) a))
  (define rec-type (sig op-locals 'A))
  (check-false (definitionally-equal? p stuck returned rec-type))
  (check-not-exn
   (lambda ()
     (normal-expression p
       '(lambda (T box sq rec A h a)
          (h (rec A A h (lambda (x) x) (box A a)) a))
       (sig op-locals '(Id A (rec A A h (lambda (x) x) (box A a)) a)))))
  (check-equal? (normal-declaration p 'factor)
                '(lambda (x1) (lambda (x2) (lambda (x3) (lambda (x4)
                  (lambda (x5) (lambda (x6) refl)))))))
  (check-true (definitionally-equal? p
    '(lambda (T box sq rec A a)
       (incl T A A (lambda (x) x) (class T box A A (lambda (x) x) a)))
    '(lambda (T box sq rec A a) a)
    (sig '([A : U] [a : A]) 'A)))
  (check-true (definitionally-equal? p
    '(lambda (T box sq rec A P x w) (ref-incl T A P (ref-intro T box A P x w)))
    '(lambda (T box sq rec A P x w) x)
    (sig '([A : U] [P : (-> A U)] [x : A] [w : (P x)]) 'A)))
  (check-not-exn
   (lambda ()
     (normal-expression p
       '(lambda (T box sq rec A h a)
          (ind-beta T box sq rec A (lambda (t) A) (lambda (t) h) (lambda (x) x) a))
       (sig op-locals
        '(Id A (ind T box sq rec A (lambda (t) A) (lambda (t) h)
                   (lambda (x) x) (box A a)) a)))))
  (for ([case (in-list
     (list
      (cons '(lambda (T box sq rec A h a) refl)
            (sig op-locals '(Id A (rec A A h (lambda (x) x) (box A a)) a)))
      (cons '(lambda (T box sq rec A P z) (car z))
            (sig '([A : U] [P : (-> A U)] [z : (Exists T A P)]) 'A))
      (cons '(lambda (T box sq rec A t) t)
            (sig '([A : U] [t : (T A)]) 'A))
      (cons '(lambda (T box sq rec A t)
               (rec A A (lambda (x y) refl) (lambda (x) x) t))
            (sig '([A : U] [t : (T A)]) 'A))
      (cons '(lambda (T box sq rec A a)
               (rec A A (lambda (x) x) (box A a)))
            (sig '([A : U] [a : A]) 'A))
      (cons '(lambda (T box sq rec A a)
              (rec A U (lambda (x y) refl) (lambda (x) A) (box A a)))
            (sig '([A : U] [a : A]) 'U))))])
    (check-exn exn:fail:pre-pie?
      (lambda () (normal-expression p (car case) (cdr case))))))

(module+ test
  (define q (read-program-file fixture))
  (define beta-type
    '(Pi ([T : (-> U U)] [box : (Pi ([A : U]) (-> A (T A)))]
          [rec : (Pi ([A : U] [C : U]) (-> (Prop C) (-> A C) (T A) C))]) Endo))
  (check-false (definitionally-equal? q 'example-stuck
              '(lambda (T box rec) identity-word) beta-type))
  (check-not-exn
   (lambda () (normal-declaration q 'example-proof))))
