(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))

(define-map stakeholder-analysis
  { stakeholder-id: principal }
  {
    organization: (string-ascii 100),
    influence-level: (string-ascii 20),
    support-status: (string-ascii 20),
    key-concerns: (string-ascii 300)
  }
)

(define-map communication-plans
  { plan-id: uint }
  {
    initiative-name: (string-ascii 100),
    target-audience: (string-ascii 100),
    communication-strategy: (string-ascii 300),
    timeline-days: uint,
    created-date: uint
  }
)

(define-map content-materials
  { material-id: uint }
  {
    plan-id: uint,
    material-type: (string-ascii 50),
    content-summary: (string-ascii 300),
    distribution-channels: (string-ascii 100),
    approval-status: (string-ascii 20)
  }
)

(define-map engagement-tracking
  { engagement-id: uint }
  {
    plan-id: uint,
    engagement-type: (string-ascii 50),
    participants-reached: uint,
    sentiment-score: uint,
    response-rate-percent: uint,
    tracked-date: uint
  }
)

(define-data-var next-plan-id uint u1)
(define-data-var next-material-id uint u1)
(define-data-var next-engagement-id uint u1)

(define-public (analyze-stakeholder (stakeholder principal) (org (string-ascii 100)) (influence (string-ascii 20)) (support (string-ascii 20)) (concerns (string-ascii 300)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set stakeholder-analysis
      { stakeholder-id: stakeholder }
      {
        organization: org,
        influence-level: influence,
        support-status: support,
        key-concerns: concerns
      }
    )
    (ok true)
  )
)

(define-public (create-communication-plan (initiative (string-ascii 100)) (audience (string-ascii 100)) (strategy (string-ascii 300)) (timeline uint))
  (let ((plan-id (var-get next-plan-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (map-set communication-plans
        { plan-id: plan-id }
        {
          initiative-name: initiative,
          target-audience: audience,
          communication-strategy: strategy,
          timeline-days: timeline,
          created-date: u0
        }
      )
      (var-set next-plan-id (+ plan-id u1))
      (ok plan-id)
    )
  )
)

(define-public (develop-content (plan-id uint) (material-type (string-ascii 50)) (summary (string-ascii 300)) (channels (string-ascii 100)))
  (let ((material-id (var-get next-material-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (map-set content-materials
        { material-id: material-id }
        {
          plan-id: plan-id,
          material-type: material-type,
          content-summary: summary,
          distribution-channels: channels,
          approval-status: "pending"
        }
      )
      (var-set next-material-id (+ material-id u1))
      (ok material-id)
    )
  )
)

(define-public (track-engagement (plan-id uint) (engagement-type (string-ascii 50)) (reached uint) (sentiment uint) (response-rate uint))
  (let ((engagement-id (var-get next-engagement-id)))
    (begin
      (map-set engagement-tracking
        { engagement-id: engagement-id }
        {
          plan-id: plan-id,
          engagement-type: engagement-type,
          participants-reached: reached,
          sentiment-score: sentiment,
          response-rate-percent: response-rate,
          tracked-date: u0
        }
      )
      (var-set next-engagement-id (+ engagement-id u1))
      (ok engagement-id)
    )
  )
)

(define-read-only (get-stakeholder (stakeholder-id principal))
  (map-get? stakeholder-analysis { stakeholder-id: stakeholder-id })
)

(define-read-only (get-plan (plan-id uint))
  (map-get? communication-plans { plan-id: plan-id })
)
