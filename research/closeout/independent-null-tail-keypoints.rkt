#lang racket/base
(require racket/list racket/string racket/file racket/port racket/match)
(define argv (current-command-line-arguments))
(unless (= (vector-length argv) 1) (error 'usage "repository"))
(define root (path->complete-path (vector-ref argv 0)))
(define main (build-path root "main.rkt"))
(define rd (dynamic-require main 'read-program))
(define names (dynamic-require main 'program-declarations))
(define bad? (dynamic-require main 'exn:fail:pre-pie?))
(define unknown? (dynamic-require main 'exn:fail:budget?))
(define (src rel) (file->string (build-path root rel)))
(define (show x) (format "~s\n" x))
(define (forms->text fs) (apply string-append (map show fs)))
(define prefix (src "examples/identity.pp"))
(define (replay label source expected [limit 100000000])
  (define-values (r cpu wall gc)
    (time-apply (lambda () (with-handlers ([bad? (lambda (e) (exn-message e))]
                                            [unknown? (lambda (_) 'no-judgment)])
          (length (names (rd (open-input-string source) label #:budget limit))))) '()))
  (printf "~a result ~s cpu ~a wall ~a gc ~a\n" label (car r) cpu wall gc)
  (unless (if (string? expected) (and (string? (car r)) (string-contains? (car r) expected)) (equal? (car r) expected))
    (error label "unexpected result ~s" (car r)))
  (flush-output))
(define (min-budget s)
 (define (ok? n) (with-handlers ([unknown? (lambda (_) #f)]) (rd (open-input-string s) #:budget n) #t))
 (define hi (let loop ([n 1000]) (cond [(ok? n) n] [(>= n 100000000) (error 'min-budget "no judgment at cap")] [else (loop (min (* n 2) 100000000))])))
 (let loop ([lo 0] [hi hi]) (if (= (+ lo 1) hi) hi (let ([m (quotient (+ lo hi) 2)]) (if (ok? m) (loop lo m) (loop m hi))))))
(define (type-of fs style)
  (cond [(null? fs) 'Null]
        [(eq? style 'null) (list 'Sigma fs 'Null)]
        [(null? (cdr fs)) (caddr (car fs))]
        [else (list 'Sigma (drop-right fs 1) (caddr (last fs)))]))
(define (pack-shape vals style)
 (cond [(null? vals) 'null]
       [(eq? style 'null) (foldr (lambda (x y) (list 'pack x y)) 'null vals)]
       [else (foldr (lambda (x y) (list 'pack x y)) (last vals) (drop-right vals 1))]))
(define (rebuild fs tail) (foldr (lambda (x y) (list 'pack x y)) tail fs))
(define (split-fields r fs style result body)
 (let loop ([scrutinee r] [taken '()] [rest fs])
   (define x (car rest))
   (define number (length rest))
   (define y (if (and (eq? style 'last) (= number 2)) (cadr rest)
                 (string->symbol (format "~a-tail" x))))
   (cond [(and (eq? style 'last) (= number 1)) (body (append taken (list scrutinee)) #f)]
         [else (list 'split scrutinee (list 'z (result (rebuild taken 'z)))
           (list (list x y)
             (cond [(and (eq? style 'last) (= number 2)) (body (append taken (list x y)) #f)]
                   [(and (eq? style 'null) (= number 1)) (body (append taken (list x)) y)]
                   [else (loop y (append taken (list x)) (cdr rest))])))])))
(define (proj x i len style)
  (define c (for/fold ([t x]) ([_ (in-range i)]) (list 'cdr t)))
  (if (and (eq? style 'last) (= i (sub1 len))) c (list 'car c)))
(define (annot r t) (list 'ann r t))
(define marked-fields '([T : U] [x : T] [proof : (Id T x x)]))
(define mark-vars '(T x proof))
(define (marked-case style)
 (define ty (type-of marked-fields style))
 (define (p n) (proj 'p n 3 style))
 (define (ret q) (list 'Self (annot q ty)))
 (define body (split-fields 'p mark-vars style ret (lambda (xs u) (last xs))))
 (forms->text
  (list
   (list ': 'Self (list '-> ty 'U))
   (list 'define '(Self p) (list 'Id (p 0) (p 1) (p 1)))
   (list ': 'certificate (list 'Pi (list (list 'p ': ty)) '(Self p)))
   (list 'define '(certificate p) body)
   '(: example (Pi ([x : Word]) (Id Word x x)))
   (list 'define '(example x) (list 'certificate (annot (pack-shape '(Word x refl) style) ty))))))
(define old (type-of marked-fields 'last))
(define new (type-of marked-fields 'null))
(define conversion-text
 (forms->text
  (append-map
   (lambda (style dst fn src-type dst-type)
    (list (list ': fn (list '-> src-type dst-type))
          (list 'define (list fn 'p)
             (split-fields 'p mark-vars style (lambda (_) dst-type)
                (lambda (xs u) (pack-shape xs dst))))))
   '(last null) '(null last) '(to-null from-null) (list old new) (list new old))))
(define (old-path q) (list 'Id old (list 'from-null (list 'to-null (annot q old))) (annot q old)))
(define (new-path q) (list 'Id new (list 'to-null (list 'from-null (annot q new))) (annot q new)))
(define rounds
 (forms->text
  (list
   (list ': 'old-round (list 'Pi (list (list 'p ': old)) (old-path 'p)))
   (list 'define '(old-round p) (split-fields 'p mark-vars 'last old-path (lambda (xs u) 'refl)))
   (list ': 'new-round (list 'Pi (list (list 'p ': new)) (new-path 'p)))
   (list 'define '(new-round p)
     (split-fields 'p mark-vars 'null new-path
       (lambda (xs u)
        (list 'J (list 'unit-contract u)
         (list 'v 'e (list 'Id new (pack-shape xs 'null) (rebuild xs 'v))) 'refl)))))))
(define largemotive #<<SRC
(: unit-large-dependent (Pi ([p : Null]) (Sigma ([T : U]) (Id Null null p))))
(define (unit-large-dependent p)
  (split p (z (Sigma ([T : U]) (Id Null null z)))
    ((x e) (J e (y q (Sigma ([T : U]) (Id Null null (pack y q)))) (pack Word refl)))))
(: dep-beta (Id U (car (unit-large-dependent null)) Word))
(define dep-beta refl)
(: unit-beta-dep (Id Null (unit-elim (lambda (p) Null) null null) null))
(define unit-beta-dep refl)
SRC
)
(define ctp-prefix
 (string-join
  (list (src "research/experiments/ctp/category.pp")
        (src "research/experiments/architecture-audit-49/path-end-category.pp")
        (car (string-split (src "research/experiments/architecture-audit-49/path-category.pp") "(: Selector U)"))
        (src "research/experiments/ctp-constructors/opposite.pp")
        (src "research/experiments/ctp-constructors/product.pp")
        (src "research/experiments/ctp-constructors/category-constructors.pp")) "\n"))
(define cat-fields
 '([O : U] [H : (-> O O U)] [E : (Pi ([A : O] [B : O]) (-> (H A B) (H A B) U))]
   [unit : (Pi ([A : O]) (H A A))]
   [comp : (Pi ([A : O] [B : O] [C : O]) (-> (H B C) (H A B) (H A C)))]
   [laws : (CategoryLaws O H E unit comp)]))
(define cat-vars '(O H E unit comp laws))
(define (ctp-case style)
 (define ty (type-of cat-fields style))
 (define (q n) (proj 'p n 6 style))
 (define (ret x) (list 'LawsAt (annot x ty)))
 (define body (split-fields 'p cat-vars style ret (lambda (xs u) (last xs))))
 (forms->text
  (list
   (list ': 'LawsAt (list '-> ty 'U))
   (list 'define '(LawsAt p) (cons 'CategoryLaws (for/list ([i (in-range 5)]) (q i))))
   (list ': 'laws-of (list 'Pi (list (list 'p ': ty)) '(LawsAt p)))
   (list 'define '(laws-of p) body)
   (list ': 'Example ty)
   (list 'define 'Example (pack-shape
            '(Selector (PathEndArr Selector TwoWord) (PathEndEq Selector TwoWord)
               (PathEndId Selector TwoWord) (PathEndComp Selector TwoWord)
               (PathEndLaws Selector TwoWord)) style))
   (list ': 'observed-laws '(CategoryLaws Selector (PathEndArr Selector TwoWord) (PathEndEq Selector TwoWord) (PathEndId Selector TwoWord) (PathEndComp Selector TwoWord)))
   '(define observed-laws (laws-of Example)))))
(replay 'identity prefix 23)
(replay 'unit-large-dependent (string-append prefix largemotive) 26)
(replay 'no-unit-eta (string-append prefix "(: impossible (Pi ([p : Null]) (Id Null null p))) (define (impossible p) refl)") "refl requires definitionally equal endpoints")
(replay 'no-onefield-defeq (string-append prefix "(: impossible (Id U Word (Pair Word Null))) (define impossible refl)") "refl requires definitionally equal endpoints")
(replay 'zero-binders-pi "(: x U) (define x (Pi () Word))" "Pi and Sigma need at least one binder")
(replay 'zero-binders-sigma "(: x U) (define x (Sigma () Word))" "Pi and Sigma need at least one binder")
(replay 'size-and-eta (string-append prefix (src "research/experiments/null-tail/size-and-eta.pp")) 34)
(replay 'large-field-not-small (string-append prefix "(: Bad U) (define Bad (Sigma ([A : U]) Null))") "large type is not an inhabitant of U")
(replay 'zero-vs-one-null (string-append prefix "(: Bad (Id U Null (Pair Null Null))) (define Bad refl)") "refl requires definitionally equal endpoints")
(replay 'opaque-null-no-defeq (string-append prefix "(: sealed-u Null) (define-opaque sealed-u null) (: Bad (Id Null sealed-u null)) (define Bad refl)") "refl requires definitionally equal endpoints")
(replay 'opaque-null-contract (string-append prefix "(: sealed-u Null) (define-opaque sealed-u null) (: proof (Id Null null sealed-u)) (define proof (unit-contract sealed-u))") 25)
(replay 'roundtrips (string-append prefix conversion-text rounds) 27)

(for ([s (list prefix
               (string-append prefix (marked-case 'last))
               (string-append prefix (marked-case 'null))
               ctp-prefix
               (string-append ctp-prefix (ctp-case 'last))
               (string-append ctp-prefix (ctp-case 'null)))]
      [label '(identity marked-last marked-null ctp-prefix ctp-last ctp-null)]
      [fuel '(2191 3321 4159 1666446 11822848 12083695)]
      [count '(23 26 26 86 90 90)])
  (replay (format "~a budget-1" label) s 'no-judgment (sub1 fuel))
  (replay (format "~a budget" label) s count fuel))
