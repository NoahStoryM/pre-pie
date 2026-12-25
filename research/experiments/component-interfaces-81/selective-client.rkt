#lang pre-pie
(require "api.rkt" "selective.rkt")
(define (public-carrier [w : Word]) : (cell-api-Cell known-type-sealed-ops) w)
(define (shared-type [w : (cell-api-Cell proof-only)]) : (cell-api-Cell known-type-sealed-ops) w)
(define (opaque-op-law [w : Word]) : (= Word ((cell-api-read known-type-sealed-ops) ((cell-api-make known-type-sealed-ops) w)) w)
  (client known-type-sealed-ops w))
(define (refl-works [w : Word]) : (= Word ((cell-api-read proof-only) ((cell-api-make proof-only) w)) w) (refl Word w))
