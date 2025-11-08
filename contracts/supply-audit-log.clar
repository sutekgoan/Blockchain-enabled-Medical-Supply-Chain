(define-constant ERR_INVALID_CATEGORY u100)

(define-data-var next-event-id uint u1)

(define-map events
  { id: uint }
  {
    actor: principal,
    category: uint,
    ref: (buff 32),
    at: uint,
  }
)

(define-public (record
    (category uint)
    (ref (buff 32))
  )
  (if (> category u0)
    (let ((id (var-get next-event-id)))
      (begin
        (map-set events { id: id } {
          actor: tx-sender,
          category: category,
          ref: ref,
          at: stacks-block-height,
        })
        (var-set next-event-id (+ id u1))
        (ok id)
      )
    )
    (err ERR_INVALID_CATEGORY)
  )
)

(define-read-only (get-event (id uint))
  (map-get? events { id: id })
)

(define-read-only (count)
  (let ((n (var-get next-event-id)))
    (if (> n u1)
      (- n u1)
      u0
    )
  )
)

(define-read-only (next)
  (var-get next-event-id)
)
