;; title: credential-issuer
;; version: 1.0.0
;; summary: Mints soulbound credentials with program metadata
;; description: Issues non-transferable academic credentials to verified students

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-credential-exists (err u102))
(define-constant err-credential-not-found (err u103))
(define-constant err-invalid-issuer (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-revoked (err u106))

;; Data Variables
(define-data-var credential-id-nonce uint u0)
(define-data-var total-credentials-issued uint u0)

;; Data Maps
(define-map credentials
  { credential-id: uint }
  {
    student: principal,
    institution: (string-ascii 100),
    degree-type: (string-ascii 50),
    major: (string-ascii 100),
    issue-date: uint,
    graduation-year: uint,
    program-hash: (buff 32),
    is-revoked: bool
  }
)

(define-map student-credentials
  { student: principal }
  { credential-ids: (list 50 uint) }
)

(define-map authorized-issuers
  { issuer: principal }
  {
    institution: (string-ascii 100),
    is-active: bool,
    authorized-date: uint
  }
)

(define-map credential-metadata
  { credential-id: uint }
  {
    ipfs-hash: (string-ascii 64),
    additional-data: (string-ascii 256)
  }
)

;; Authorization Functions
(define-public (authorize-issuer (issuer principal) (institution (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-issuers
      { issuer: issuer }
      {
        institution: institution,
        is-active: true,
        authorized-date: stacks-block-height
      }
    ))
  )
)

(define-public (revoke-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? authorized-issuers { issuer: issuer })
      issuer-data
        (ok (map-set authorized-issuers
          { issuer: issuer }
          (merge issuer-data { is-active: false })
        ))
      err-not-authorized
    )
  )
)

;; Credential Issuance
(define-public (issue-credential
  (student principal)
  (institution (string-ascii 100))
  (degree-type (string-ascii 50))
  (major (string-ascii 100))
  (graduation-year uint)
  (program-hash (buff 32))
  (ipfs-hash (string-ascii 64))
)
  (let
    (
      (credential-id (+ (var-get credential-id-nonce) u1))
      (issuer-info (unwrap! (map-get? authorized-issuers { issuer: tx-sender }) err-not-authorized))
    )
    (asserts! (get is-active issuer-info) err-invalid-issuer)
    (asserts! (> graduation-year u2000) err-invalid-data)
    (asserts! (> (len degree-type) u0) err-invalid-data)
    
    (map-set credentials
      { credential-id: credential-id }
      {
        student: student,
        institution: institution,
        degree-type: degree-type,
        major: major,
        issue-date: stacks-block-height,
        graduation-year: graduation-year,
        program-hash: program-hash,
        is-revoked: false
      }
    )
    
    (map-set credential-metadata
      { credential-id: credential-id }
      {
        ipfs-hash: ipfs-hash,
        additional-data: ""
      }
    )
    
    (match (map-get? student-credentials { student: student })
      existing-creds
        (map-set student-credentials
          { student: student }
          { credential-ids: (unwrap-panic (as-max-len? (append (get credential-ids existing-creds) credential-id) u50)) }
        )
      (map-set student-credentials
        { student: student }
        { credential-ids: (list credential-id) }
      )
    )
    
    (var-set credential-id-nonce credential-id)
    (var-set total-credentials-issued (+ (var-get total-credentials-issued) u1))
    (ok credential-id)
  )
)

(define-public (revoke-credential (credential-id uint))
  (let
    (
      (cred (unwrap! (map-get? credentials { credential-id: credential-id }) err-credential-not-found))
      (issuer-info (unwrap! (map-get? authorized-issuers { issuer: tx-sender }) err-not-authorized))
    )
    (asserts! (get is-active issuer-info) err-invalid-issuer)
    (asserts! (is-eq (get institution cred) (get institution issuer-info)) err-not-authorized)
    
    (ok (map-set credentials
      { credential-id: credential-id }
      (merge cred { is-revoked: true })
    ))
  )
)

;; Read-Only Functions
(define-read-only (get-credential (credential-id uint))
  (map-get? credentials { credential-id: credential-id })
)

(define-read-only (get-student-credentials (student principal))
  (map-get? student-credentials { student: student })
)

(define-read-only (is-authorized-issuer (issuer principal))
  (match (map-get? authorized-issuers { issuer: issuer })
    issuer-data (get is-active issuer-data)
    false
  )
)

(define-read-only (get-total-credentials)
  (ok (var-get total-credentials-issued))
)

(define-read-only (verify-credential-active (credential-id uint))
  (match (map-get? credentials { credential-id: credential-id })
    cred (ok (not (get is-revoked cred)))
    err-credential-not-found
  )
)

(define-read-only (get-credential-metadata (credential-id uint))
  (map-get? credential-metadata { credential-id: credential-id })
)

(define-read-only (get-issuer-info (issuer principal))
  (map-get? authorized-issuers { issuer: issuer })
)

