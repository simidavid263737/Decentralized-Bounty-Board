(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-already-completed (err u107))
(define-constant err-self-assignment (err u108))
(define-constant err-already-rated (err u109))
(define-constant err-not-completed (err u110))
(define-constant err-invalid-rating (err u111))
(define-constant err-bounty-expired (err u112))

(define-data-var next-bounty-id uint u1)
(define-data-var platform-fee-rate uint u250)

(define-map bounties
  { bounty-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    reward: uint,
    assignee: (optional principal),
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint),
    expires-at: uint
  }
)

(define-map user-stats
  { user: principal }
  {
    bounties-created: uint,
    bounties-completed: uint,
    total-earned: uint,
    total-spent: uint,
    rating-sum: uint,
    rating-count: uint
  }
)

(define-map bounty-applications
  { bounty-id: uint, applicant: principal }
  {
    message: (string-ascii 200),
    applied-at: uint
  }
)

(define-map bounty-ratings
  { bounty-id: uint, rater: principal }
  {
    rating: uint,
    rated-at: uint
  }
)

(define-read-only (get-bounty (bounty-id uint))
  (map-get? bounties { bounty-id: bounty-id })
)

(define-read-only (get-user-stats (user principal))
  (default-to
    { bounties-created: u0, bounties-completed: u0, total-earned: u0, total-spent: u0, rating-sum: u0, rating-count: u0 }
    (map-get? user-stats { user: user })
  )
)

(define-read-only (get-next-bounty-id)
  (var-get next-bounty-id)
)

(define-read-only (get-platform-fee-rate)
  (var-get platform-fee-rate)
)

(define-read-only (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-rate)) u10000)
)

(define-read-only (get-application (bounty-id uint) (applicant principal))
  (map-get? bounty-applications { bounty-id: bounty-id, applicant: applicant })
)

(define-read-only (get-rating (bounty-id uint) (rater principal))
  (map-get? bounty-ratings { bounty-id: bounty-id, rater: rater })
)

(define-read-only (get-user-average-rating (user principal))
  (let ((stats (get-user-stats user)))
    (if (is-eq (get rating-count stats) u0)
      u0
      (/ (get rating-sum stats) (get rating-count stats))
    )
  )
)

(define-read-only (is-bounty-expired (bounty-id uint))
  (match (get-bounty bounty-id)
    bounty (> burn-block-height (get expires-at bounty))
    false
  )
)

(define-private (update-user-stats-created (user principal) (amount uint))
  (let ((current-stats (get-user-stats user)))
    (map-set user-stats
      { user: user }
      (merge current-stats {
        bounties-created: (+ (get bounties-created current-stats) u1),
        total-spent: (+ (get total-spent current-stats) amount)
      })
    )
  )
)

(define-private (update-user-stats-completed (user principal) (amount uint))
  (let ((current-stats (get-user-stats user)))
    (map-set user-stats
      { user: user }
      (merge current-stats {
        bounties-completed: (+ (get bounties-completed current-stats) u1),
        total-earned: (+ (get total-earned current-stats) amount)
      })
    )
  )
)

(define-private (update-user-rating (user principal) (rating uint))
  (let ((current-stats (get-user-stats user)))
    (map-set user-stats
      { user: user }
      (merge current-stats {
        rating-sum: (+ (get rating-sum current-stats) rating),
        rating-count: (+ (get rating-count current-stats) u1)
      })
    )
  )
)

(define-public (create-bounty (title (string-ascii 100)) (description (string-ascii 500)) (reward uint) (duration uint))
  (let ((bounty-id (var-get next-bounty-id)))
    (asserts! (> reward u0) err-invalid-amount)
    (asserts! (> duration u0) err-invalid-amount)
    (try! (stx-transfer? reward tx-sender (as-contract tx-sender)))
    (map-set bounties
      { bounty-id: bounty-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        reward: reward,
        assignee: none,
        status: "open",
        created-at: burn-block-height,
        completed-at: none,
        expires-at: (+ burn-block-height duration)
      }
    )
    (update-user-stats-created tx-sender reward)
    (var-set next-bounty-id (+ bounty-id u1))
    (ok bounty-id)
  )
)

(define-public (apply-for-bounty (bounty-id uint) (message (string-ascii 200)))
  (let ((bounty (unwrap! (get-bounty bounty-id) err-not-found)))
    (asserts! (is-eq (get status bounty) "open") err-invalid-status)
    (asserts! (not (is-bounty-expired bounty-id)) err-bounty-expired)
    (asserts! (not (is-eq tx-sender (get creator bounty))) err-self-assignment)
    (asserts! (is-none (get-application bounty-id tx-sender)) err-already-exists)
    (map-set bounty-applications
      { bounty-id: bounty-id, applicant: tx-sender }
      {
        message: message,
        applied-at: burn-block-height
      }
    )
    (ok true)
  )
)

(define-public (assign-bounty (bounty-id uint) (assignee principal))
  (let ((bounty (unwrap! (get-bounty bounty-id) err-not-found)))
    (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
    (asserts! (is-eq (get status bounty) "open") err-invalid-status)
    (asserts! (not (is-bounty-expired bounty-id)) err-bounty-expired)
    (asserts! (is-some (get-application bounty-id assignee)) err-not-found)
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty {
        assignee: (some assignee),
        status: "assigned"
      })
    )
    (ok true)
  )
)

(define-public (submit-work (bounty-id uint))
  (let ((bounty (unwrap! (get-bounty bounty-id) err-not-found)))
    (asserts! (is-eq (get status bounty) "assigned") err-invalid-status)
    (asserts! (is-eq tx-sender (unwrap! (get assignee bounty) err-unauthorized)) err-unauthorized)
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { status: "submitted" })
    )
    (ok true)
  )
)

(define-public (approve-work (bounty-id uint))
  (let (
    (bounty (unwrap! (get-bounty bounty-id) err-not-found))
    (assignee (unwrap! (get assignee bounty) err-not-found))
    (reward (get reward bounty))
    (platform-fee (calculate-platform-fee reward))
    (payout (- reward platform-fee))
  )
    (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
    (asserts! (is-eq (get status bounty) "submitted") err-invalid-status)
    (try! (as-contract (stx-transfer? payout tx-sender assignee)))
    (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty {
        status: "completed",
        completed-at: (some burn-block-height)
      })
    )
    (update-user-stats-completed assignee payout)
    (ok true)
  )
)

(define-public (reject-work (bounty-id uint))
  (let ((bounty (unwrap! (get-bounty bounty-id) err-not-found)))
    (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
    (asserts! (is-eq (get status bounty) "submitted") err-invalid-status)
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { status: "assigned" })
    )
    (ok true)
  )
)

(define-public (cancel-bounty (bounty-id uint))
  (let (
    (bounty (unwrap! (get-bounty bounty-id) err-not-found))
    (reward (get reward bounty))
  )
    (asserts! (is-eq tx-sender (get creator bounty)) err-unauthorized)
    (asserts! (or (is-eq (get status bounty) "open") (is-eq (get status bounty) "assigned")) err-invalid-status)
    (try! (as-contract (stx-transfer? reward tx-sender (get creator bounty))))
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { status: "cancelled" })
    )
    (ok true)
  )
)

(define-public (set-platform-fee-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-rate u1000) err-invalid-amount)
    (var-set platform-fee-rate new-rate)
    (ok true)
  )
)

(define-public (withdraw-platform-fees (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
    (ok true)
  )
)

(define-public (rate-bounty (bounty-id uint) (rating uint))
  (let (
    (bounty (unwrap! (get-bounty bounty-id) err-not-found))
    (assignee (unwrap! (get assignee bounty) err-not-found))
  )
    (asserts! (is-eq (get status bounty) "completed") err-not-completed)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (is-none (get-rating bounty-id tx-sender)) err-already-rated)
    (asserts! (or (is-eq tx-sender (get creator bounty)) (is-eq tx-sender assignee)) err-unauthorized)
    (map-set bounty-ratings
      { bounty-id: bounty-id, rater: tx-sender }
      {
        rating: rating,
        rated-at: burn-block-height
      }
    )
    (let ((rated-user (if (is-eq tx-sender (get creator bounty)) assignee (get creator bounty))))
      (update-user-rating rated-user rating)
    )
    (ok true)
  )
)

(define-public (expire-bounty (bounty-id uint))
  (let (
    (bounty (unwrap! (get-bounty bounty-id) err-not-found))
    (reward (get reward bounty))
  )
    (asserts! (is-bounty-expired bounty-id) err-invalid-status)
    (asserts! (or (is-eq (get status bounty) "open") (is-eq (get status bounty) "assigned")) err-invalid-status)
    (try! (as-contract (stx-transfer? reward tx-sender (get creator bounty))))
    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { status: "expired" })
    )
    (ok true)
  )
)