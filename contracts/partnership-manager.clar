(define-map partnerships
  { partner-id: principal }
  {
    name: (string-ascii 256),
    evaluation-score: uint,
    integration-stage: (string-ascii 100),
    contract-status: (string-ascii 50),
    monthly-revenue: uint
  }
)

(define-map vendor-evaluations
  { partner-id: principal, criterion: (string-ascii 100) }
  {
    score: uint,
    notes: (string-ascii 500),
    evaluator: principal
  }
)

(define-map performance-metrics
  { partner-id: principal, metric-type: (string-ascii 100) }
  {
    current-value: uint,
    target-value: uint,
    trend: (string-ascii 20)
  }
)

(define-data-var total-partnerships uint u0)
(define-data-var contract-owner principal tx-sender)

(define-public (register-partner (partner principal) (name (string-ascii 256)) (initial-revenue uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (asserts! (is-none (map-get? partnerships { partner-id: partner })) (err u101))
    (map-set partnerships
      { partner-id: partner }
      {
        name: name,
        evaluation-score: u0,
        integration-stage: "onboarding",
        contract-status: "active",
        monthly-revenue: initial-revenue
      }
    )
    (var-set total-partnerships (+ (var-get total-partnerships) u1))
    (ok partner)
  )
)

(define-public (submit-vendor-evaluation (partner principal) (criterion (string-ascii 100)) (score uint) (notes (string-ascii 500)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (asserts! (<= score u100) (err u102))
    (asserts! (is-some (map-get? partnerships { partner-id: partner })) (err u103))
    (map-set vendor-evaluations
      { partner-id: partner, criterion: criterion }
      {
        score: score,
        notes: notes,
        evaluator: tx-sender
      }
    )
    (ok true)
  )
)

(define-public (update-integration-stage (partner principal) (new-stage (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (match (map-get? partnerships { partner-id: partner })
      partnership
        (begin
          (map-set partnerships
            { partner-id: partner }
            (merge partnership
              {
                integration-stage: new-stage
              }
            )
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (record-performance-metric (partner principal) (metric-type (string-ascii 100)) (current-value uint) (target-value uint) (trend (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (asserts! (is-some (map-get? partnerships { partner-id: partner })) (err u103))
    (map-set performance-metrics
      { partner-id: partner, metric-type: metric-type }
      {
        current-value: current-value,
        target-value: target-value,
        trend: trend
      }
    )
    (ok true)
  )
)

(define-public (update-monthly-revenue (partner principal) (new-revenue uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (match (map-get? partnerships { partner-id: partner })
      partnership
        (begin
          (map-set partnerships
            { partner-id: partner }
            (merge partnership
              {
                monthly-revenue: new-revenue
              }
            )
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (update-contract-status (partner principal) (status (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u100))
    (match (map-get? partnerships { partner-id: partner })
      partnership
        (begin
          (map-set partnerships
            { partner-id: partner }
            (merge partnership
              {
                contract-status: status
              }
            )
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-read-only (get-partnership (partner principal))
  (map-get? partnerships { partner-id: partner })
)

(define-read-only (get-vendor-evaluation (partner principal) (criterion (string-ascii 100)))
  (map-get? vendor-evaluations { partner-id: partner, criterion: criterion })
)

(define-read-only (get-performance-metric (partner principal) (metric-type (string-ascii 100)))
  (map-get? performance-metrics { partner-id: partner, metric-type: metric-type })
)

(define-read-only (get-total-partnerships)
  (var-get total-partnerships)
)

