#lang racket/base
(require rackunit racket/runtime-path "../../../main.rkt")
(define-runtime-path subset "subset.pp")

(module+ test
  (define p (read-program-file subset))
  (define same-raw '(Pi ([x : Word] [p : (P x)] [q : (P x)]) (Rep Word P)))
  (define same-sealed '(Pi ([x : Word] [p : (P x)] [q : (P x)]) T))
  (define to-word '(Pi ([x : Word] [p : (P x)]) Word))
  (check-false (definitionally-equal? p '(lambda (x p q) (put Word P x p))
                                       '(lambda (x p q) (put Word P x q)) same-raw))
  (check-false (definitionally-equal? p '(lambda (x p q) (make-T x p))
                                       '(lambda (x p q) (make-T x q)) same-sealed))
  (check-false (definitionally-equal? p '(lambda (x p) (view-T (make-T x p)))
                                       '(lambda (x p) x) to-word))
  (check-true (definitionally-equal? p '(lambda (x p) (inc Word P (put Word P x p)))
                                      '(lambda (x p) x) to-word))
  (check-false (definitionally-equal? p 'T '(Rep Word P) 'U))
  (check-false (definitionally-equal? p 'T 'FullT 'U))
  (for ([item (in-list
              (list
               (cons '(lambda (r) (cdr r)) '(Pi ([r : T]) (P (view-T r))))
               (cons '(lambda (x p) (pack x p)) '(Pi ([x : Word] [p : (P x)]) T))
               (cons '(lambda (r) r) '(-> T FullT))
               (cons '(lambda (x p) refl)
                     '(Pi ([x : Word] [p : (P x)]) (Id Word (view-T (make-T x p)) x)))
               (cons '(lambda (x p q) refl)
                     '(Pi ([x : Word] [p : (P x)] [q : (P x)])
                           (Id (Rep Word P) (put Word P x p) (put Word P x q))))
               (cons '(lambda (x p q) refl)
                     '(Pi ([x : Word] [p : (P x)] [q : (P x)])
                           (Id T (make-T x p) (make-T x q))))))])
    (check-exn exn:fail:pre-pie?
      (lambda () (normal-expression p (car item) (cdr item)))))
  (check-true (definitionally-equal? p
              '(lambda (x p) (fiber-to-member Word P x (member-to-fiber Word P x p)))
              '(lambda (x p) p) '(Pi ([x : Word] [p : (P x)]) (P x))))
  (define witness-family '(lambda (x) (-> Word Word Word)))
  (define left-pack (list 'put 'Endo witness-family 'choose '(lambda (a b) a)))
  (define right-pack (list 'put 'Endo witness-family 'choose '(lambda (a b) b)))
  (define two-form (list 'Rep 'Endo witness-family))
  (check-false (definitionally-equal? p left-pack right-pack two-form))
  (check-true (definitionally-equal? p (list 'inc 'Endo witness-family left-pack)
                                      (list 'inc 'Endo witness-family right-pack) 'Endo))
  ;; This rejects judgmental refl; the separate model refutes a general Id.
  (check-exn exn:fail:pre-pie?
    (lambda () (normal-expression p 'refl (list 'Id two-form left-pack right-pack)))))
