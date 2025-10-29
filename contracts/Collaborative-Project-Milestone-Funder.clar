(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-MILESTONE-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-MILESTONE-ALREADY-COMPLETED (err u104))
(define-constant ERR-MILESTONE-NOT-READY (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u107))
(define-constant ERR-FUNDING-PERIOD-ENDED (err u108))
(define-constant ERR-MILESTONE-ALREADY-FUNDED (err u109))

(define-data-var next-project-id uint u1)
(define-data-var next-milestone-id uint u1)

(define-map projects
  { project-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    total-funding-goal: uint,
    total-raised: uint,
    created-at: uint,
    active: bool
  }
)

(define-map milestones
  { milestone-id: uint }
  {
    project-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 300),
    funding-goal: uint,
    raised-amount: uint,
    deadline: uint,
    completed: bool,
    approved: bool
  }
)

(define-map project-funders
  { project-id: uint, funder: principal }
  { amount: uint }
)

(define-map milestone-funders
  { milestone-id: uint, funder: principal }
  { amount: uint }
)

(define-map user-project-contributions
  { user: principal, project-id: uint }
  { total-contributed: uint }
)

(define-public (create-project (title (string-ascii 100)) (description (string-ascii 500)) (total-goal uint))
  (let
    (
      (project-id (var-get next-project-id))
      (current-block burn-block-height)
    )
    (asserts! (> total-goal u0) ERR-INVALID-AMOUNT)
    (map-set projects
      { project-id: project-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        total-funding-goal: total-goal,
        total-raised: u0,
        created-at: current-block,
        active: true
      }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

(define-public (create-milestone (project-id uint) (title (string-ascii 100)) (description (string-ascii 300)) (funding-goal uint) (deadline uint))
  (let
    (
      (milestone-id (var-get next-milestone-id))
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    (asserts! (is-eq (get creator project) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> funding-goal u0) ERR-INVALID-AMOUNT)
    (asserts! (> deadline burn-block-height) ERR-INVALID-AMOUNT)
    (map-set milestones
      { milestone-id: milestone-id }
      {
        project-id: project-id,
        title: title,
        description: description,
        funding-goal: funding-goal,
        raised-amount: u0,
        deadline: deadline,
        completed: false,
        approved: false
      }
    )
    (var-set next-milestone-id (+ milestone-id u1))
    (ok milestone-id)
  )
)

(define-public (fund-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (current-contribution (default-to { amount: u0 } (map-get? project-funders { project-id: project-id, funder: tx-sender })))
      (user-total (default-to { total-contributed: u0 } (map-get? user-project-contributions { user: tx-sender, project-id: project-id })))
    )
    (asserts! (get active project) ERR-PROJECT-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set projects
      { project-id: project-id }
      (merge project { total-raised: (+ (get total-raised project) amount) })
    )
    (map-set project-funders
      { project-id: project-id, funder: tx-sender }
      { amount: (+ (get amount current-contribution) amount) }
    )
    (map-set user-project-contributions
      { user: tx-sender, project-id: project-id }
      { total-contributed: (+ (get total-contributed user-total) amount) }
    )
    (ok amount)
  )
)

(define-public (fund-milestone (milestone-id uint) (amount uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (project (unwrap! (map-get? projects { project-id: (get project-id milestone) }) ERR-PROJECT-NOT-FOUND))
      (current-contribution (default-to { amount: u0 } (map-get? milestone-funders { milestone-id: milestone-id, funder: tx-sender })))
    )
    (asserts! (get active project) ERR-PROJECT-NOT-FOUND)
    (asserts! (not (get completed milestone)) ERR-MILESTONE-ALREADY-COMPLETED)
    (asserts! (<= burn-block-height (get deadline milestone)) ERR-FUNDING-PERIOD-ENDED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone { raised-amount: (+ (get raised-amount milestone) amount) })
    )
    (map-set milestone-funders
      { milestone-id: milestone-id, funder: tx-sender }
      { amount: (+ (get amount current-contribution) amount) }
    )
    (ok amount)
  )
)

(define-public (complete-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (project (unwrap! (map-get? projects { project-id: (get project-id milestone) }) ERR-PROJECT-NOT-FOUND))
    )
    (asserts! (is-eq (get creator project) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get completed milestone)) ERR-MILESTONE-ALREADY-COMPLETED)
    (asserts! (>= (get raised-amount milestone) (get funding-goal milestone)) ERR-MILESTONE-NOT-READY)
    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone { completed: true, approved: true })
    )
    (ok true)
  )
)

(define-public (withdraw-milestone-funds (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (project (unwrap! (map-get? projects { project-id: (get project-id milestone) }) ERR-PROJECT-NOT-FOUND))
      (withdrawal-amount (get raised-amount milestone))
    )
    (asserts! (is-eq (get creator project) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get completed milestone) ERR-MILESTONE-NOT-READY)
    (asserts! (get approved milestone) ERR-MILESTONE-NOT-READY)
    (asserts! (> withdrawal-amount u0) ERR-INVALID-AMOUNT)
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender (get creator project))))
    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone { raised-amount: u0 })
    )
    (ok withdrawal-amount)
  )
)

(define-public (deactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    (asserts! (is-eq (get creator project) tx-sender) ERR-NOT-AUTHORIZED)
    (map-set projects
      { project-id: project-id }
      (merge project { active: false })
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-project-contribution (project-id uint) (funder principal))
  (map-get? project-funders { project-id: project-id, funder: funder })
)

(define-read-only (get-milestone-contribution (milestone-id uint) (funder principal))
  (map-get? milestone-funders { milestone-id: milestone-id, funder: funder })
)

(define-read-only (get-user-total-contribution (user principal) (project-id uint))
  (map-get? user-project-contributions { user: user, project-id: project-id })
)

(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

(define-read-only (get-next-milestone-id)
  (var-get next-milestone-id)
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-milestone-funded (milestone-id uint))
  (match (map-get? milestones { milestone-id: milestone-id })
    milestone (>= (get raised-amount milestone) (get funding-goal milestone))
    false
  )
)

(define-read-only (get-milestone-funding-progress (milestone-id uint))
  (match (map-get? milestones { milestone-id: milestone-id })
    milestone
      {
        raised: (get raised-amount milestone),
        goal: (get funding-goal milestone),
        percentage: (/ (* (get raised-amount milestone) u100) (get funding-goal milestone))
      }
    { raised: u0, goal: u0, percentage: u0 }
  )
)
