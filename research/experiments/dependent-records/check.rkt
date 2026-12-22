#lang racket/base
(require racket/list racket/port racket/runtime-path rackunit
         "surface.rkt" "../../../main.rkt")
(define-runtime-path stock "../ctp/category.pp")
(define-runtime-path sample "ctp-records.pp")
(define (read-datums file)
  (parameterize ([current-readtable #f] [read-accept-reader #f]
                 [read-accept-lang #f] [read-accept-compiled #f] [read-accept-graph #f])
    (call-with-input-file file (lambda (in) (port->list read in)))))
(define prior (read-datums stock))
(define examples (read-datums sample))
;; Stock checker normalizes many repeated annotations. This is an explicit
;; experimental budget, not a change to the production-default checker.
(define (check forms [reference prior])
  (define source
    (with-output-to-string
      (lambda () (for ([d (in-list (append reference (expand-records forms #:context reference)))])
                   (write d) (newline)))))
  (read-program (open-input-string source) 'dependent-record-probe #:budget 100000000))
(module+ main
  (define p (check examples))
  (printf "Checked ctp record bridge: ~s\n"
          (take-right (program-declarations p) 10)))
(module+ test
  (define p (check examples))
  (for ([name '(ConcreteSetoid EndRecord EndConstRecord Tdemo NamedHomCalculation NamedDiagonalMatchesStock)])
    (check-not-false (memq name (program-declarations p))))
  (check-true (definitionally-equal? p 'NamedDiagonal 'FlipDiagonal '(-> TwoWord TwoWord)
                                   #:budget 100000000))
  ;; A type-valued template parameter depends on the caller's x. The
  ;; template-bound x must not capture that x, even when applied to y.
  (check-not-false
   (memq 'Captured
    (program-declarations
     (check
      '((record (Capture P) ([a : Word] [k : (Pi ([x : Word]) P)]))
        (: Captured (Pi ([x : Word] [y : Word]) (Id Word x x)))
        (define (Captured x y)
          ((get (Capture (Id Word x x))
                (make-record (Capture (Id Word x x)) x (lambda (x) refl)) k) y)))
      '()))))
  (define eta-interface
    '((record PairW ([a : Word] [b : Word]))
      (: Eta (Pi ([p : (Record PairW)])
                  (Id (Record PairW)
                      (make-record PairW (get PairW p a) (get PairW p b)) p)))))
  (check-exn #rx"refl requires definitionally equal endpoints"
             (lambda () (check (append eta-interface '((define (Eta p) refl))) '())))
  (check-not-false
   (memq 'Eta
         (program-declarations
          (check
           (append eta-interface
                   '((define (Eta p)
                       (split p
                         (q (Id (Record PairW)
                                (make-record PairW (get PairW q a) (get PairW q b)) q))
                         ((a b) refl)))))
           '()))))
  (check-exn #rx"unbound name A"
             (lambda () (check '((record Forward ([w : A] [A : U]))
                                  (: Invalid (Record Forward))
                                  (define Invalid Word)) '())))
  (check-exn #rx"type mismatch"
             (lambda () (check '((record Typed ([A : U] [w : A]))
                                  (: Bad (-> Word (Record Typed)))
                                  (define (Bad w) (make-record Typed w Word))) '())))
  (check-exn #rx"refl requires definitionally equal endpoints"
             (lambda () (check '((record Witness ([a : Word] [b : Word] [p : (Id Word a b)]))
                                  (: Bad (-> Word Word (Record Witness)))
                                  (define (Bad a b) (make-record Witness a b refl))) '())))
  (check-exn #rx"unknown field"
             (lambda () (expand-records '((record Witness ([a : Word]))
                                          (define (get-a p) (get Witness p missing))))))
  ;; A declaration's free names cannot be filled at a later expansion.
  (check-exn #rx"unbound name Missing"
             (lambda ()
               (expand-records
                '((record R ([x : Missing])) (: Missing U) (define Missing Word)))))
  (check-exn #rx"unused record parameter P"
             (lambda ()
               (expand-records '((record (R P) ([a : Word]))))))
  (check-exn #rx"unbound name DoesNotExist"
             (lambda ()
               (expand-records
                '((record (R P) ([a : P]))
                  (: f (-> Word (Record (R DoesNotExist))))
                  (define (f x) x)))))
  (check-exn #rx"unknown record.*R"
             (lambda ()
               (expand-records '((record Later ([x : (Record R)]))
                                 (record R ([x : Word]))))))
  (check-exn #rx"duplicate"
             (lambda () (expand-records '((: Bad (Pi ([x : Word] [x : Word]) Word)))))))
