#lang racket/base
(require racket/match)
(provide (struct-out Var) (struct-out Global) (struct-out Univ) (struct-out Word)
         (struct-out Sigma) (struct-out Pack) (struct-out Split) (struct-out Pi) (struct-out Lam) (struct-out App)
         core->datum)
;; Only the elaborator constructs checked terms. Indices count surrounding
;; binders, innermost first; a global is an atom from the signature's namespace.
(struct Var (index) #:transparent)
(struct Global (id name) #:transparent)
(struct Univ () #:transparent)
(struct Word () #:transparent)
(struct Sigma (domain codomain) #:transparent)
(struct Pack (first second) #:transparent)
;; Motive binds the scrutinee; branch binds first then second.
(struct Split (scrutinee motive branch) #:transparent)
(struct Pi (domain codomain) #:transparent)
(struct Lam (body) #:transparent)
(struct App (operator operand) #:transparent)

(define (core->datum term)
  (define globals (make-hasheq))
  (let visit ([t term])
    (match t
      [(Global _ name) (hash-set! globals name #t)]
      [(or (Sigma a b) (Pack a b) (Pi a b) (App a b)) (visit a) (visit b)]
      [(Split p m k) (visit p) (visit m) (visit k)]
      [(Lam b) (visit b)]
      [_ (void)]))
  (define serial 0)
  (define (new-name)
    (set! serial (add1 serial))
    (define name (string->symbol (format "x~a" serial)))
    (if (hash-has-key? globals name) (new-name) name))
  (let print ([t term] [names '()])
    (match t
      [(Var i) (list-ref names i)]
      [(Global _ name) name]
      [(Univ) 'U]
      [(Word) 'Word]
      [(or (Pi a b) (Sigma a b))
       (define x (new-name))
       (list (if (Pi? t) 'Pi 'Sigma) (list (list x ': (print a names)))
             (print b (cons x names)))]
      [(Pack a b) (list 'pack (print a names) (print b names))]
      [(Split p m k)
       (define pp (print p names))
       (define z (new-name))
       (define mm (print m (cons z names)))
       (define x (new-name))
       (define y (new-name))
       (list 'split pp (list z mm)
             (list (list x y) (print k (list* y x names))))]
      [(Lam b) (let ([x (new-name)]) (list 'lambda (list x) (print b (cons x names))))]
      [(App f a) (list (print f names) (print a names))])))
