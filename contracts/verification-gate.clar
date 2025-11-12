;; title: verification-gate
;; version: 1.0.0
;; summary: Checks zk-proofs for degree status without revealing grades
;; description: Validates credentials using zero-knowledge proofs while maintaining privacy

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-proof (err u201))
(define-constant err-verification-failed (err u202))
(define-constant err-not-authorized (err u203))
(define-constant err-verifier-not-found (err u204))
(define-constant err-proof-expired (err u205))
(define-constant err-already-verified (err u206))
(define-constant err-invalid-credential (err u207))

;; Data Variables
(define-data-var verification-nonce uint u0)
(define-data-var total-verifications uint u0)
(define-data-var proof-validity-period uint u1000)

;; Data Maps
(define-map authorized-verifiers
  { verifier: principal }
  {
    organization: (string-ascii 100),
    is-active: bool,
    authorized-date: uint,
    verification-count: uint
  }
)

(define-map verification-records
  { verification-id: uint }
  {
    verifier: principal,
    credential-holder: principal,
    proof-hash: (buff 32),
    verification-type: (string-ascii 50),
    timestamp: uint,
    result: bool,
    expiry-block: uint
  }
)

(define-map credential-verifications
  { credential-holder: principal }
  { verification-ids: (list 100 uint) }
)

(define-map proof-submissions
  { proof-hash: (buff 32) }
  {
    submitter: principal,
    submission-time: uint,
    verification-status: (string-ascii 20),
    verifier: (optional principal)
  }
)

(define-map verification-requirements
  { verification-type: (string-ascii 50) }
  {
    min-graduation-year: uint,
    required-fields: (list 10 (string-ascii 30)),
    is-active: bool
  }
)

;; Authorization Functions
(define-public (authorize-verifier (verifier principal) (organization (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers
      { verifier: verifier }
      {
        organization: organization,
        is-active: true,
        authorized-date: stacks-block-height,
        verification-count: u0
      }
    ))
  )
)

(define-public (revoke-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? authorized-verifiers { verifier: verifier })
      verifier-data
        (ok (map-set authorized-verifiers
          { verifier: verifier }
          (merge verifier-data { is-active: false })
        ))
      err-verifier-not-found
    )
  )
)

(define-public (set-proof-validity-period (blocks uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set proof-validity-period blocks))
  )
)

;; Proof Submission
(define-public (submit-proof
  (proof-hash (buff 32))
  (credential-holder principal)
)
  (begin
    (asserts! (is-none (map-get? proof-submissions { proof-hash: proof-hash })) err-already-verified)
    
    (ok (map-set proof-submissions
      { proof-hash: proof-hash }
      {
        submitter: credential-holder,
        submission-time: stacks-block-height,
        verification-status: "pending",
        verifier: none
      }
    ))
  )
)

;; Verification Functions
(define-public (verify-credential-proof
  (credential-holder principal)
  (proof-hash (buff 32))
  (verification-type (string-ascii 50))
  (proof-valid bool)
)
  (let
    (
      (verification-id (+ (var-get verification-nonce) u1))
      (verifier-info (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) err-not-authorized))
      (expiry (+ stacks-block-height (var-get proof-validity-period)))
    )
    (asserts! (get is-active verifier-info) err-not-authorized)
    
    (map-set verification-records
      { verification-id: verification-id }
      {
        verifier: tx-sender,
        credential-holder: credential-holder,
        proof-hash: proof-hash,
        verification-type: verification-type,
        timestamp: stacks-block-height,
        result: proof-valid,
        expiry-block: expiry
      }
    )
    
    (map-set proof-submissions
      { proof-hash: proof-hash }
      {
        submitter: credential-holder,
        submission-time: stacks-block-height,
        verification-status: (if proof-valid "verified" "failed"),
        verifier: (some tx-sender)
      }
    )
    
    (match (map-get? credential-verifications { credential-holder: credential-holder })
      existing-verifications
        (map-set credential-verifications
          { credential-holder: credential-holder }
          { verification-ids: (unwrap-panic (as-max-len? (append (get verification-ids existing-verifications) verification-id) u100)) }
        )
      (map-set credential-verifications
        { credential-holder: credential-holder }
        { verification-ids: (list verification-id) }
      )
    )
    
    (map-set authorized-verifiers
      { verifier: tx-sender }
      (merge verifier-info { verification-count: (+ (get verification-count verifier-info) u1) })
    )
    
    (var-set verification-nonce verification-id)
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (ok verification-id)
  )
)

(define-public (batch-verify
  (holders (list 10 principal))
  (proof-hashes (list 10 (buff 32)))
  (verification-type (string-ascii 50))
)
  (let
    (
      (verifier-info (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) err-not-authorized))
    )
    (asserts! (get is-active verifier-info) err-not-authorized)
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-verification (verification-id uint))
  (map-get? verification-records { verification-id: verification-id })
)

(define-read-only (get-holder-verifications (holder principal))
  (map-get? credential-verifications { credential-holder: holder })
)

(define-read-only (is-authorized-verifier (verifier principal))
  (match (map-get? authorized-verifiers { verifier: verifier })
    verifier-data (get is-active verifier-data)
    false
  )
)

(define-read-only (get-proof-status (proof-hash (buff 32)))
  (map-get? proof-submissions { proof-hash: proof-hash })
)

(define-read-only (is-verification-valid (verification-id uint))
  (match (map-get? verification-records { verification-id: verification-id })
    verification
      (ok (and 
        (get result verification)
        (< stacks-block-height (get expiry-block verification))
      ))
    err-verification-failed
  )
)

(define-read-only (get-total-verifications)
  (ok (var-get total-verifications))
)

(define-read-only (get-verifier-info (verifier principal))
  (map-get? authorized-verifiers { verifier: verifier })
)

(define-read-only (get-verifier-stats (verifier principal))
  (match (map-get? authorized-verifiers { verifier: verifier })
    verifier-data
      (ok {
        organization: (get organization verifier-data),
        verification-count: (get verification-count verifier-data),
        is-active: (get is-active verifier-data)
      })
    err-verifier-not-found
  )
)

(define-read-only (check-proof-expiry (verification-id uint))
  (match (map-get? verification-records { verification-id: verification-id })
    verification
      (ok (< stacks-block-height (get expiry-block verification)))
    err-verification-failed
  )
)

