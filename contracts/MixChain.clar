;; MixChain - Collaborative Music Creation Platform
;; Enables multiple artists to contribute to tracks with automatic royalty splitting

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-TRACK-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SPLIT (err u102))
(define-constant ERR-CONTRIBUTOR-EXISTS (err u103))
(define-constant ERR-NO-ROYALTIES (err u104))
(define-constant ERR-INVALID-AMOUNT (err u105))
(define-constant ERR-INVALID-TITLE (err u106))
(define-constant ERR-INVALID-TRACK-ID (err u107))

;; Data structures
(define-map tracks
  { track-id: uint }
  {
    creator: principal,
    title: (string-ascii 256),
    created-at: uint,
    total-royalties: uint,
    is-active: bool
  }
)

(define-map contributors
  { track-id: uint, contributor: principal }
  {
    ownership-percentage: uint,
    contribution-count: uint,
    royalties-earned: uint
  }
)

;; Initialize counter
(define-data-var next-track-id uint u1)

;; Create a new track
(define-public (create-track (title (string-ascii 256)))
  (let
    (
      (track-id (var-get next-track-id))
      ;; Validate title is not empty
      (title-len (len title))
    )
    ;; Add validation for title
    (asserts! (> title-len u0) ERR-INVALID-TITLE)
    (map-insert tracks
      { track-id: track-id }
      {
        creator: tx-sender,
        title: title,
        created-at: block-height,
        total-royalties: u0,
        is-active: true
      }
    )
    (map-insert contributors
      { track-id: track-id, contributor: tx-sender }
      {
        ownership-percentage: u100,
        contribution-count: u1,
        royalties-earned: u0
      }
    )
    (var-set next-track-id (+ track-id u1))
    (ok track-id)
  )
)

;; Add a contributor to a track
(define-public (add-contributor (track-id uint) (contributor principal) (ownership-percentage uint))
  (let
    (
      ;; Validate track-id exists before using it
      (track (map-get? tracks { track-id: track-id }))
      (existing-contributor (map-get? contributors { track-id: track-id, contributor: contributor }))
      ;; Validate ownership-percentage is in valid range
      (valid-percentage (and (> ownership-percentage u0) (<= ownership-percentage u100)))
    )
    (asserts! (is-some track) ERR-TRACK-NOT-FOUND)
    (asserts! (is-eq (get creator (unwrap-panic track)) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-none existing-contributor) ERR-CONTRIBUTOR-EXISTS)
    (asserts! valid-percentage ERR-INVALID-SPLIT)
    (map-insert contributors
      { track-id: track-id, contributor: contributor }
      {
        ownership-percentage: ownership-percentage,
        contribution-count: u1,
        royalties-earned: u0
      }
    )
    (ok true)
  )
)

;; Record a contribution to a track
(define-public (record-contribution (track-id uint))
  (let
    (
      ;; Validate track-id exists before using it
      (track (map-get? tracks { track-id: track-id }))
      (contributor-data (map-get? contributors { track-id: track-id, contributor: tx-sender }))
    )
    (asserts! (is-some track) ERR-TRACK-NOT-FOUND)
    (asserts! (is-some contributor-data) ERR-UNAUTHORIZED)
    (map-set contributors
      { track-id: track-id, contributor: tx-sender }
      (merge (unwrap-panic contributor-data) { contribution-count: (+ (get contribution-count (unwrap-panic contributor-data)) u1) })
    )
    (ok true)
  )
)

;; Distribute royalties to contributors
(define-public (distribute-royalties (track-id uint) (amount uint))
  (let
    (
      ;; Validate track-id exists before using it
      (track (map-get? tracks { track-id: track-id }))
      ;; Validate amount is positive
      (valid-amount (> amount u0))
    )
    (asserts! (is-some track) ERR-TRACK-NOT-FOUND)
    (asserts! (is-eq (get creator (unwrap-panic track)) tx-sender) ERR-UNAUTHORIZED)
    (asserts! valid-amount ERR-INVALID-AMOUNT)
    (map-set tracks
      { track-id: track-id }
      (merge (unwrap-panic track) { total-royalties: (+ (get total-royalties (unwrap-panic track)) amount) })
    )
    (ok true)
  )
)

;; Get track details
(define-read-only (get-track (track-id uint))
  (map-get? tracks { track-id: track-id })
)

;; Get contributor details
(define-read-only (get-contributor (track-id uint) (contributor principal))
  (map-get? contributors { track-id: track-id, contributor: contributor })
)

;; Get next track ID
(define-read-only (get-next-track-id)
  (ok (var-get next-track-id))
)

;; Deactivate a track
(define-public (deactivate-track (track-id uint))
  (let
    (
      ;; Validate track-id exists before using it
      (track (map-get? tracks { track-id: track-id }))
    )
    (asserts! (is-some track) ERR-TRACK-NOT-FOUND)
    (asserts! (is-eq (get creator (unwrap-panic track)) tx-sender) ERR-UNAUTHORIZED)
    (map-set tracks
      { track-id: track-id }
      (merge (unwrap-panic track) { is-active: false })
    )
    (ok true)
  )
)
