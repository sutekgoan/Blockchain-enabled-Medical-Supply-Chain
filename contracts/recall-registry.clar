(define-data-var admin (optional principal) none)
(define-data-var initialized bool false)
(define-map manufacturers
  { who: principal }
  { enabled: bool }
)
(define-map recalls
  { id: (buff 64) }
  {
    reason: (string-utf8 200),
    active: bool,
    issuer: principal,
    created-on: uint,
    resolved-on: (optional uint),
  }
)
(define-constant ERR_ALREADY_INITIALIZED u100)
(define-constant ERR_NOT_ADMIN u101)
(define-constant ERR_NOT_MANUFACTURER u102)
(define-constant ERR_ALREADY_RECALLED u103)
(define-constant ERR_NOT_FOUND u104)
(define-constant ERR_NOT_ACTIVE u105)
(define-constant ERR_UNAUTHORIZED u106)

(define-read-only (is-admin (who principal))
  (match (var-get admin)
    a (is-eq a who)
    false
  )
)

(define-read-only (is-initialized)
  (var-get initialized)
)

(define-read-only (is-manufacturer (who principal))
  (match (map-get? manufacturers { who: who })
    m (get enabled m)
    false
  )
)

(define-read-only (get-admin)
  (var-get admin)
)

(define-public (initialize)
  (if (var-get initialized)
    (err ERR_ALREADY_INITIALIZED)
    (begin
      (var-set admin (some tx-sender))
      (var-set initialized true)
      (ok true)
    )
  )
)

(define-public (set-manufacturer
    (who principal)
    (enabled bool)
  )
  (if (match (var-get admin)
      a (is-eq a tx-sender)
      false
    )
    (begin
      (map-set manufacturers { who: who } { enabled: enabled })
      (ok true)
    )
    (err ERR_NOT_ADMIN)
  )
)

(define-public (issue-recall
    (id (buff 64))
    (reason (string-utf8 200))
  )
  (if (is-manufacturer tx-sender)
    (match (map-get? recalls { id: id })
      r (if (get active r)
        (err ERR_ALREADY_RECALLED)
        (begin
          (map-set recalls { id: id } {
            reason: reason,
            active: true,
            issuer: tx-sender,
            created-on: stacks-block-height,
            resolved-on: none,
          })
          (print {
            event: "recall-issued",
            id: id,
            issuer: tx-sender,
            height: stacks-block-height,
          })
          (ok true)
        )
      )
      (begin
        (map-set recalls { id: id } {
          reason: reason,
          active: true,
          issuer: tx-sender,
          created-on: stacks-block-height,
          resolved-on: none,
        })
        (print {
          event: "recall-issued",
          id: id,
          issuer: tx-sender,
          height: stacks-block-height,
        })
        (ok true)
      )
    )
    (err ERR_NOT_MANUFACTURER)
  )
)

(define-public (resolve-recall (id (buff 64)))
  (match (map-get? recalls { id: id })
    r (if (get active r)
      (if (or
          (is-eq tx-sender (get issuer r))
          (match (var-get admin)
            a (is-eq a tx-sender)
            false
          )
        )
        (begin
          (map-set recalls { id: id } {
            reason: (get reason r),
            active: false,
            issuer: (get issuer r),
            created-on: (get created-on r),
            resolved-on: (some stacks-block-height),
          })
          (print {
            event: "recall-resolved",
            id: id,
            resolver: tx-sender,
            height: stacks-block-height,
          })
          (ok true)
        )
        (err ERR_UNAUTHORIZED)
      )
      (err ERR_NOT_ACTIVE)
    )
    (err ERR_NOT_FOUND)
  )
)

(define-read-only (get-recall (id (buff 64)))
  (map-get? recalls { id: id })
)

(define-read-only (is-recalled (id (buff 64)))
  (match (map-get? recalls { id: id })
    r (get active r)
    false
  )
)
