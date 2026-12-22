#lang racket/base
(require racket/file racket/list racket/match racket/port racket/runtime-path
         racket/string (prefix-in stock: "../../../main.rkt")
         (only-in "../dependent-records/surface.rkt" expand-records))
(define-runtime-path root "../../..")
(define-runtime-path ctp "../ctp/category.pp")
(define-runtime-path records "../dependent-records/ctp-records.pp")
(define (datums path)
  (call-with-input-file path (lambda (in) (port->list read in))))
(define prior (datums ctp))
(define integrated (append prior (expand-records (datums records) #:context prior)))
(define (source forms)
  (with-output-to-string
    (lambda () (for ([d forms]) (write d) (newline)))))
(define samples (map source (list prior integrated)))
(define (via reader q budget? limit)
  (with-handlers ([budget? (lambda (_) 'no-judgment)])
    (reader (open-input-string q) #:budget limit)))
(define (threshold reader q budget?)
  (let loop ([lo 0] [hi 100000000])
    (if (= (add1 lo) hi) hi
        (let ([mid (quotient (+ lo hi) 2)])
          (if (eq? (via reader q budget? mid) 'no-judgment)
              (loop mid hi) (loop lo mid))))))
(define (replay tag reader budget? count)
  (for ([q samples] [label '(ctp integrated)])
    ;; Verify the expected deterministic boundary first; scan only when
    ;; the version or sample demonstrably differs.
    (define hint
      (case tag
        [(stock) (if (eq? label 'ctp) 860124 22063278)]
        [else (if (eq? label 'ctp) 513503 4729382)]))
    (define n
      (if (and (eq? (via reader q budget? (sub1 hint)) 'no-judgment)
               (not (eq? (via reader q budget? hint) 'no-judgment)))
          hint
          (threshold reader q budget?)))
    (define-values (results cpu wall gc)
      (time-apply (lambda () (count (via reader q budget? 100000000))) '()))
    (printf "~a ~a declarations ~s ticks ~a CPU ~ams wall ~ams GC ~ams\n"
            tag label (car results) n cpu wall gc)
    (unless (and (eq? (via reader q budget? (sub1 n)) 'no-judgment)
                 (equal? (count (via reader q budget? n)) (car results)))
      (error 'measure "threshold mismatch"))))
(replay 'stock stock:read-program stock:exn:fail:budget?
        (lambda (p) (length (stock:program-declarations p))))

(define (projection-fixture width uses opaque? factored?)
  (define slots (for/list ([i (in-range 1 width)]) (string->symbol (format "x~a" i))))
  (define last-slot (last slots))
  (define facts
    '((: projected-A U) (define projected-A (get R r A))
      (: projected-last (-> projected-A projected-A))))
  (define T (if factored? 'projected-A '(get R r A)))
  (source
   (expand-records
    (append
     `((record R ([A : U] ,@(map (lambda (x) (list x ': '(-> A A))) slots)))
       (: r (Record R))
       (,(if opaque? 'define-opaque 'define) r
        (make-record R Word ,@(map (lambda (_) '(lambda (a) a)) slots))))
     (if factored? (append facts `((define projected-last (get R r ,last-slot)))) '())
     (append-map (lambda (i)
                   (define f (string->symbol (format "f~a" i)))
                   `((: ,f (-> ,T ,T))
                     (define ,f ,(if factored? 'projected-last `(get R r ,last-slot)))))
                 (range uses))))))
(for* ([width '(3 6 9)] [opaque? '(#f #t)] [factor? '(#f #t)])
  (printf "projections width ~a opaque? ~a factored? ~a ticks ~a\n"
          width opaque? factor?
          (threshold stock:read-program (projection-fixture width 12 opaque? factor?)
                     stock:exn:fail:budget?)))

;; Only active on --candidate. The frozen source is copied to a disposable
;; directory, where the one counterfactual conversion routine is installed.
(when (equal? (current-command-line-arguments) #("--candidate"))
  (define tmp (make-temporary-file "prepie-counterfactual-~a" 'directory))
  (dynamic-wind
    void
    (lambda ()
      (copy-directory/files (build-path root "private") (build-path tmp "private"))
      (copy-file (build-path root "main.rkt") (build-path tmp "main.rkt"))
      (define file (build-path tmp "private" "normalize.rkt"))
      (define original (file->string file))
      (define new
        (string-replace original
                        "(define (convertible? a b reveal)\n  (equal? (normalize a reveal) (normalize b reveal)))"
#<<DIFF
(define (convertible? a b reveal)
  (or (let same ([a a] [b b])
        (tick!)
        (or (eq? a b)
            (match* (a b)
              [((Var n) (Var m)) (= n m)]
              [((Global i _) (Global j _)) (eq? i j)]
              [((Univ) (Univ)) #t]
              [((Word) (Word)) #t]
              [((Refl) (Refl)) #t]
              [((Pi a b) (Pi c d)) (and (same a c) (same b d))]
              [((Sigma a b) (Sigma c d)) (and (same a c) (same b d))]
              [((Pack a b) (Pack c d)) (and (same a c) (same b d))]
              [((Lam a) (Lam b)) (same a b)]
              [((App f a) (App g b)) (and (same f g) (same a b))]
              [((Split p m k) (Split q n l)) (and (same p q) (same m n) (same k l))]
              [((J p m k) (J q n l)) (and (same p q) (same m n) (same k l))]
              [((Id a x y) (Id b u v)) (and (same a b) (same x u) (same y v))]
              [(_ _) #f])))
      (equal? (normalize a reveal) (normalize b reveal))))
DIFF
))
      (unless (not (equal? new original)) (error 'measure "stock normalizer pattern changed"))
      (display-to-file new file #:exists 'truncate/replace)
      (define main (build-path tmp "main.rkt"))
      (define count (dynamic-require main 'program-declarations))
      (replay 'metered-equality-first (dynamic-require main 'read-program)
              (dynamic-require main 'exn:fail:budget?)
              (lambda (p) (length (count p)))))
    (lambda () (delete-directory/files tmp))))
