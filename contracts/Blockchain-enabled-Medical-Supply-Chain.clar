(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_TRANSITION (err u103))
(define-constant ERR_EXPIRED (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))
(define-constant ERR_QUALITY_THRESHOLD (err u106))

(define-data-var next-product-id uint u1)
(define-data-var next-batch-id uint u1)
(define-data-var contract-paused bool false)

(define-map manufacturers
    principal
    {
        name: (string-ascii 100),
        license-number: (string-ascii 50),
        verified: bool,
        registration-block: uint,
    }
)

(define-map products
    uint
    {
        manufacturer: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        price: uint,
        created-at: uint,
    }
)

(define-map product-batches
    uint
    {
        product-id: uint,
        manufacturer: principal,
        quantity: uint,
        manufacturing-date: uint,
        expiry-date: uint,
        status: (string-ascii 20),
        current-holder: principal,
        temperature-range: (string-ascii 20),
    }
)

(define-map supply-chain-log
    uint
    {
        batch-id: uint,
        from-holder: principal,
        to-holder: principal,
        location: (string-ascii 100),
        timestamp: uint,
        temperature: int,
        humidity: uint,
        verified: bool,
    }
)

(define-map authorized-distributors
    principal
    bool
)
(define-map authorized-retailers
    principal
    bool
)
(define-map authorized-hospitals
    principal
    bool
)

(define-data-var next-log-id uint u1)
(define-data-var minimum-quality-score uint u70)

(define-map batch-quality-scores
    uint
    {
        score: uint,
        violations: uint,
        compliant-transfers: uint,
        last-updated: uint,
    }
)

(define-read-only (get-manufacturer (manufacturer principal))
    (map-get? manufacturers manufacturer)
)

(define-read-only (get-product (product-id uint))
    (map-get? products product-id)
)

(define-read-only (get-batch (batch-id uint))
    (map-get? product-batches batch-id)
)

(define-read-only (get-supply-log (log-id uint))
    (map-get? supply-chain-log log-id)
)

(define-read-only (is-authorized-distributor (distributor principal))
    (default-to false (map-get? authorized-distributors distributor))
)

(define-read-only (is-authorized-retailer (retailer principal))
    (default-to false (map-get? authorized-retailers retailer))
)

(define-read-only (is-authorized-hospital (hospital principal))
    (default-to false (map-get? authorized-hospitals hospital))
)

(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

(define-read-only (get-next-product-id)
    (var-get next-product-id)
)

(define-read-only (get-next-batch-id)
    (var-get next-batch-id)
)

(define-read-only (get-batch-quality-score (batch-id uint))
    (map-get? batch-quality-scores batch-id)
)

(define-read-only (get-minimum-quality-score)
    (var-get minimum-quality-score)
)

(define-read-only (is-quality-compliant (batch-id uint))
    (match (map-get? batch-quality-scores batch-id)
        quality-info (>= (get score quality-info) (var-get minimum-quality-score))
        true
    )
)

(define-public (register-manufacturer
        (name (string-ascii 100))
        (license-number (string-ascii 50))
    )
    (begin
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        (asserts! (is-none (map-get? manufacturers tx-sender)) ERR_ALREADY_EXISTS)
        (map-set manufacturers tx-sender {
            name: name,
            license-number: license-number,
            verified: false,
            registration-block: stacks-block-height,
        })
        (ok true)
    )
)

(define-public (verify-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? manufacturers manufacturer)) ERR_NOT_FOUND)
        (map-set manufacturers manufacturer
            (merge (unwrap-panic (map-get? manufacturers manufacturer)) { verified: true })
        )
        (ok true)
    )
)

(define-public (authorize-distributor (distributor principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-distributors distributor true)
        (ok true)
    )
)

(define-public (authorize-retailer (retailer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-retailers retailer true)
        (ok true)
    )
)

(define-public (authorize-hospital (hospital principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-hospitals hospital true)
        (ok true)
    )
)

(define-public (create-product
        (name (string-ascii 100))
        (description (string-ascii 500))
        (category (string-ascii 50))
        (price uint)
    )
    (let (
            (manufacturer-info (unwrap! (map-get? manufacturers tx-sender) ERR_UNAUTHORIZED))
            (product-id (var-get next-product-id))
        )
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        (asserts! (get verified manufacturer-info) ERR_UNAUTHORIZED)
        (map-set products product-id {
            manufacturer: tx-sender,
            name: name,
            description: description,
            category: category,
            price: price,
            created-at: stacks-block-height,
        })
        (var-set next-product-id (+ product-id u1))
        (ok product-id)
    )
)

(define-public (create-batch
        (product-id uint)
        (quantity uint)
        (manufacturing-date uint)
        (expiry-date uint)
        (temperature-range (string-ascii 20))
    )
    (let (
            (product-info (unwrap! (map-get? products product-id) ERR_NOT_FOUND))
            (batch-id (var-get next-batch-id))
        )
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        (asserts! (is-eq tx-sender (get manufacturer product-info))
            ERR_UNAUTHORIZED
        )
        (asserts! (> expiry-date manufacturing-date) ERR_INVALID_TRANSITION)
        (map-set product-batches batch-id {
            product-id: product-id,
            manufacturer: tx-sender,
            quantity: quantity,
            manufacturing-date: manufacturing-date,
            expiry-date: expiry-date,
            status: "manufactured",
            current-holder: tx-sender,
            temperature-range: temperature-range,
        })
        (var-set next-batch-id (+ batch-id u1))
        (map-set batch-quality-scores batch-id {
            score: u100,
            violations: u0,
            compliant-transfers: u0,
            last-updated: stacks-block-height,
        })
        (ok batch-id)
    )
)

(define-public (transfer-batch
        (batch-id uint)
        (to-holder principal)
        (location (string-ascii 100))
        (temperature int)
        (humidity uint)
    )
    (let (
            (batch-info (unwrap! (map-get? product-batches batch-id) ERR_NOT_FOUND))
            (log-id (var-get next-log-id))
        )
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        (asserts! (is-eq tx-sender (get current-holder batch-info))
            ERR_UNAUTHORIZED
        )
        (asserts! (< stacks-block-height (get expiry-date batch-info))
            ERR_EXPIRED
        )
        (asserts!
            (or
                (is-authorized-distributor to-holder)
                (is-authorized-retailer to-holder)
                (is-authorized-hospital to-holder)
            )
            ERR_UNAUTHORIZED
        )
        (map-set product-batches batch-id
            (merge batch-info {
                current-holder: to-holder,
                status: "in-transit",
            })
        )
        (map-set supply-chain-log log-id {
            batch-id: batch-id,
            from-holder: tx-sender,
            to-holder: to-holder,
            location: location,
            timestamp: stacks-block-height,
            temperature: temperature,
            humidity: humidity,
            verified: false,
        })
        (var-set next-log-id (+ log-id u1))
        (try! (update-quality-score batch-id temperature humidity))
        (ok log-id)
    )
)

(define-public (confirm-receipt (batch-id uint))
    (let ((batch-info (unwrap! (map-get? product-batches batch-id) ERR_NOT_FOUND)))
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        (asserts! (is-eq tx-sender (get current-holder batch-info))
            ERR_UNAUTHORIZED
        )
        (map-set product-batches batch-id
            (merge batch-info { status: "delivered" })
        )
        (ok true)
    )
)

(define-public (verify-supply-log (log-id uint))
    (let ((log-info (unwrap! (map-get? supply-chain-log log-id) ERR_NOT_FOUND)))
        (asserts!
            (or
                (is-eq tx-sender CONTRACT_OWNER)
                (is-eq tx-sender (get to-holder log-info))
            )
            ERR_UNAUTHORIZED
        )
        (map-set supply-chain-log log-id (merge log-info { verified: true }))
        (ok true)
    )
)

(define-public (pause-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set contract-paused true)
        (ok true)
    )
)

(define-public (unpause-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set contract-paused false)
        (ok true)
    )
)

(define-public (revoke-distributor (distributor principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete authorized-distributors distributor)
        (ok true)
    )
)

(define-public (revoke-retailer (retailer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete authorized-retailers retailer)
        (ok true)
    )
)

(define-public (revoke-hospital (hospital principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete authorized-hospitals hospital)
        (ok true)
    )
)

(define-read-only (is-batch-expired (batch-id uint))
    (match (map-get? product-batches batch-id)
        batch-info (> stacks-block-height (get expiry-date batch-info))
        false
    )
)

(define-read-only (get-batch-status (batch-id uint))
    (match (map-get? product-batches batch-id)
        batch-info (some (get status batch-info))
        none
    )
)

(define-private (update-quality-score
        (batch-id uint)
        (temperature int)
        (humidity uint)
    )
    (let (
            (current-quality (unwrap! (map-get? batch-quality-scores batch-id) ERR_NOT_FOUND))
            (temp-violation (or (< temperature -20) (> temperature 25)))
            (humidity-violation (or (< humidity u30) (> humidity u70)))
            (is-violation (or temp-violation humidity-violation))
            (new-violations (if is-violation
                (+ (get violations current-quality) u1)
                (get violations current-quality)
            ))
            (new-compliant (if is-violation
                (get compliant-transfers current-quality)
                (+ (get compliant-transfers current-quality) u1)
            ))
            (total-transfers (+ new-violations new-compliant))
            (new-score (if (> total-transfers u0)
                (/ (* (- total-transfers new-violations) u100) total-transfers)
                u100
            ))
        )
        (map-set batch-quality-scores batch-id {
            score: new-score,
            violations: new-violations,
            compliant-transfers: new-compliant,
            last-updated: stacks-block-height,
        })
        (ok true)
    )
)

(define-public (set-minimum-quality-score (new-score uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (<= new-score u100) ERR_INVALID_TRANSITION)
        (var-set minimum-quality-score new-score)
        (ok true)
    )
)

(define-public (flag-batch-quality-violation (batch-id uint))
    (let (
            (batch-info (unwrap! (map-get? product-batches batch-id) ERR_NOT_FOUND))
            (quality-info (unwrap! (map-get? batch-quality-scores batch-id) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (< (get score quality-info) (var-get minimum-quality-score))
            ERR_QUALITY_THRESHOLD
        )
        (map-set product-batches batch-id
            (merge batch-info { status: "quality-flagged" })
        )
        (ok true)
    )
)
