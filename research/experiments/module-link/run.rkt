#lang racket/base
(require rackunit racket/list racket/match racket/file racket/path racket/port
         racket/string racket/system racket/cmdline pre-racket pre-racket/eval
         "../product-layout/lower.rkt" (only-in "../../../main.rkt" exn:fail:pre-pie? read-program definitionally-equal?))
;; Command-line assertions are fatal rather than merely printing failures.
(current-check-handler raise)
(define out (path->complete-path (command-line #:args (out) out)))
(make-directory* out)
(define (put file content)
  (define p (build-path out file))
  (display-to-file content p #:exists 'truncate/replace)
  p)
(define (target . forms)
  (with-output-to-string
    (lambda () (displayln "#lang pre-racket/base") (for ([f forms]) (write f) (newline)))))
(define (target-forms path)
  (call-with-input-file path (lambda (p)
    (port-count-lines! p)
    (unless (equal? (read-line p 'any) "#lang pre-racket/base") (error 'replay "wrong header"))
    (port->list (lambda (i) (read-syntax path i)) p))))
(define prelude #<<PRE
(: Anchor U)
(define Anchor (-> Word Word))
(: anchor Anchor)
(define (anchor x) x)
(: Null U)
(define Null (Sigma ([x : Anchor]) (Id Anchor anchor x)))
(: In U)
(define In (Pair Word (Pair Null Word)))
(: Middle U)
(define Middle (Pair (Pair Word Null) Word))
PRE
)
(define provider #<<PRODUCER
(: produce (-> In Middle))
(define (produce p) (pack (pack (cdr (cdr p)) (car (cdr p))) (car p)))
(: provider-spec (-> In Middle))
(define (provider-spec p) (pack (pack (cdr (cdr p)) (car (cdr p))) (car p)))
(: provider-proof (Pi ([p : In]) (Id Middle (produce p) (provider-spec p))))
(define (provider-proof p) refl)
PRODUCER
)
(define consumer #<<CONSUMER
(: consume (-> Middle Word))
(define (consume p) (car (car p)))
(: consumer-spec (-> Middle Word))
(define (consumer-spec p) (split p (s Word) ((q tail) (car q))))
(: consumer-proof (Pi ([p : Middle]) (Id Word (consume p) (consumer-spec p))))
(define (consumer-proof p)
  (split p (r (Id Word (consume r) (consumer-spec r))) ((ab c) refl)))
CONSUMER
)
(define whole #<<WHOLE
(: composite (-> In Word))
(define (composite p) (consume (produce p)))
(: composite-spec (-> In Word))
(define (composite-spec p) (cdr (cdr p)))
(: composite-proof (Pi ([p : In]) (Id Word (composite p) (composite-spec p))))
(define (composite-proof p) refl)
WHOLE
)
;; Native opacity witness in a single source namespace, separate from
;; experimental registry identity across translation units.
(define opaque-sample
  (read-program (open-input-string #<<OPAQUE
(: A U)
(define-opaque A (Pair Word Word))
(: Alias U)
(define Alias A)
(: B U)
(define-opaque B (Pair Word Word))
OPAQUE
)))
(check-true (definitionally-equal? opaque-sample 'A 'Alias 'U))
(check-false (definitionally-equal? opaque-sample 'A 'B 'U))
(define (pie name . parts) (put name (string-join (cons prelude parts) "\n")))
;; Registry-wide identity is separately enforced, not inferred from spelling or ABI.
(struct schema (seal carrier ordered-slots abi) #:transparent)
(struct offered (schema source generated) #:transparent)
(define registry
  (hash '(producer-v1 Middle) '(Pair (Pair Word Null) Word)
        '(other-v1 Middle) '(Pair (Pair Word Null) Word)
        '(producer-v1 In) '(Pair Word (Pair Null Word))))
(define (ordered t [rev-path '()])
  (match t
    ['Word (list (reverse rev-path))]
    ['Null '()]
    [`(Pair ,a ,b)
     (append (ordered a (cons 'left rev-path))
             (ordered b (cons 'right rev-path)))]))
(define (contract seal)
  (define carrier (hash-ref registry seal))
  (schema seal carrier (ordered carrier) 'base-v05-flat-i32))
(define M (contract '(producer-v1 Middle)))
(define client-imports (hash 'local-middle '(producer-v1 Middle)))
;; A reexport adds another name, not another birth.
(define public-imports
  (hash 'public-middle (hash-ref client-imports 'local-middle)))
(define (verify-connection offer required source-path target-path)
  (define actual (offered-schema offer))
  (unless (equal? (hash-ref registry (schema-seal required) #f) (schema-carrier required))
    (error 'link "carrier does not match seal registry"))
  (unless (equal? actual required) (error 'link "incompatible typed interface"))
  (unless (equal? (file->bytes source-path) (offered-source offer))
    (error 'link "stale checked source"))
  (unless (equal? (file->bytes target-path) (offered-generated offer))
    (error 'link "target differs from checked translation")))
(define pp (pie "provider.pp" provider))
(define cp (pie "consumer.pp" consumer))
(define wp (pie "whole.pp" provider consumer whole))
;; Provider output and consumer input are independently checked against the
;; registry carrier, not only against its width.
(define required (contract (hash-ref public-imports 'public-middle)))
(define-values (n m ps)
  (compile-export pp 'produce 'In (schema-carrier M) 'provider-spec 'provider-proof))
(define-values (k l cs)
  (compile-export cp 'consume (schema-carrier required) 'Word 'consumer-spec 'consumer-proof))
(define-values (in final ws) (compile-export wp 'composite 'In 'Word 'composite-spec 'composite-proof))
(check-equal? (list n m k l in final ps cs ws) '(2 2 2 1 2 1 (1 0) (0) (1)))
(define (decl name inputs routes)
  (define xs (for/list ([i (in-range inputs)]) (string->symbol (format "x~a" i))))
  (define ts (make-list inputs 'i32))
  `((: ,name (→ ,@ts (Values ,@(make-list (length routes) 'i32))))
    (define (,name ,@xs) (values ,@(map (lambda (i) (list-ref xs i)) routes)))))
(define lib-text (apply target (cons '(provide provider-entry) (decl 'provider-entry n ps))))
(define lib-path (put "provider.rkt" lib-text))
;; Only the local checked generator mints the offer. This is not a protocol
;; for accepting arbitrary untrusted serialized offers.
(define exported (offered M (file->bytes pp) (string->bytes/utf-8 lib-text)))
(check-equal? (contract (hash-ref client-imports 'local-middle)) required)
(check-equal? m (length (schema-ordered-slots M)))
(check-equal? k (length (schema-ordered-slots required)))
(verify-connection exported required pp lib-path)
(define consumer-decl (decl 'consume-entry k cs))
(define inputs '(19 -27))
(define imported-path
  (put "entry.rkt"
       (apply target
              (append '((require "provider.rkt") (provide probe)) consumer-decl
                      `((: probe (→ i32))
                        (define (probe)
                          (let-values ([(a b) (provider-entry ,@inputs)]) (consume-entry a b))))))))
(define whole-path
  (put "whole.rkt"
       (apply target
              (append '((provide probe)) (decl 'whole-entry in ws)
                      `((: probe (→ i32)) (define (probe) (whole-entry ,@inputs)))))))
(define (tool name . args)
  (unless (apply system* (or (find-executable-path name) (error 'replay "missing ~a" name)) args)
    (error 'replay "tool failed: ~a" name)))
(define (replay path label)
  (define forms (target-forms path))
  (check-equal? (eval-pre-racket-export (compile-pre-racket-checked forms #:tier 'base) 'probe)
                (eval-ok '(-27)))
  (for ([opt? '(#f #t)])
    (define stem (format "~a-~a" label (if opt? "opt" "unopt")))
    (define wat (compile-pre-racket forms #:tier 'base #:opt? opt?))
    (when (equal? label "linked") (check-regexp-match #rx"call [$]lib__.*__provider-entry" wat))
    (define wat-path (put (string-append stem ".wat") wat))
    (define wasm-path (build-path out (string-append stem ".wasm")))
    (tool "wat2wasm" wat-path "-o" wasm-path)
    (tool "wasm-validate" wasm-path)
    (check-equal? (string-trim (with-output-to-string (lambda () (tool "wasm-interp" wasm-path "--run-all-exports"))))
                  "probe() => i32:4294967269")))
(replay imported-path "linked")
(replay whole-path "whole")
(define In-contract (contract '(producer-v1 In)))
(check-exn #rx"incompatible typed interface"
           (lambda () (verify-connection exported In-contract pp lib-path)))
(check-exn #rx"incompatible typed interface"
           (lambda () (verify-connection exported (contract '(other-v1 Middle)) pp lib-path)))
(check-exn #rx"incompatible typed interface"
           (lambda () (verify-connection exported (struct-copy schema M [ordered-slots (reverse (schema-ordered-slots M))]) pp lib-path)))
(check-exn #rx"incompatible typed interface"
           (lambda () (verify-connection exported (struct-copy schema M [abi 'foreign]) pp lib-path)))
(define mutated-provider
  (string-replace provider
                  "(define (produce p) (pack (pack (cdr (cdr p)) (car (cdr p))) (car p)))"
                  "(define (produce p) (pack (pack (car p) (car (cdr p))) (cdr (cdr p))))"))
(define changed-pp (pie "mutated.pp" mutated-provider))
(check-exn exn:fail:pre-pie? (lambda () (compile-export changed-pp 'produce 'In (schema-carrier M) 'provider-spec 'provider-proof)))
(check-exn #rx"stale checked source"
           (lambda () (verify-connection exported M changed-pp lib-path)))
(define changed-target (put "mutated-provider.rkt"
                           (apply target (cons '(provide provider-entry) (decl 'provider-entry 2 '(0 1))))))
(check-exn #rx"target differs from checked translation"
           (lambda () (verify-connection exported M pp changed-target)))
;; Control: the frozen scalar ABI alone accepts the incorrect implementation.
(define wrong-path
  (put "wrong-entry.rkt" (string-replace (file->string imported-path) "\"provider.rkt\"" "\"mutated-provider.rkt\"")))
(check-equal? (eval-pre-racket-export (compile-pre-racket-checked (target-forms wrong-path) #:tier 'base) 'probe)
              (eval-ok '(19)))
(displayln "Independent source checks; whole and linked Path A/Wasm off/on; alias identity; seven rejections and an ABI-only control.")
