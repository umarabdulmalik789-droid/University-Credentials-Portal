## Overview

This pull request introduces two core smart contracts for the University Credentials Portal: `credential-issuer` and `verification-gate`. These contracts enable universities to issue soulbound academic credentials and allow third parties to verify credentials using zero-knowledge proofs without exposing sensitive student data.

## Contracts Added

### credential-issuer.clar (196 lines)

A comprehensive credential issuance system that mints non-transferable academic credentials with embedded program metadata.

**Key Features:**
- Authorization system for institutional issuers
- Credential minting with program metadata (degree type, major, institution, graduation year)
- Credential revocation capability for institutions
- Student credential tracking and history
- IPFS integration for additional metadata storage
- Soulbound implementation (credentials tied to student identity)

**Public Functions:**
- `authorize-issuer` - Contract owner authorizes institutional issuers
- `revoke-issuer` - Contract owner revokes issuer authorization
- `issue-credential` - Authorized issuers mint credentials for students
- `revoke-credential` - Issuers can revoke credentials from their institution

**Read-Only Functions:**
- `get-credential` - Retrieve credential details by ID
- `get-student-credentials` - Get all credential IDs for a student
- `is-authorized-issuer` - Check if an address is an authorized issuer
- `get-total-credentials` - Total credentials issued on the platform
- `verify-credential-active` - Check if credential is active (not revoked)
- `get-credential-metadata` - Retrieve IPFS and additional metadata
- `get-issuer-info` - Get information about an issuer

### verification-gate.clar (259 lines)

A privacy-preserving verification system that validates credentials using zero-knowledge proofs without exposing grades or detailed academic records.

**Key Features:**
- Authorization system for verifiers (employers, institutions, etc.)
- Proof submission and verification workflow
- Time-limited verification results with configurable expiry
- Batch verification support for multiple credentials
- Verification statistics tracking
- Privacy-preserving validation (binary results without sensitive data)

**Public Functions:**
- `authorize-verifier` - Contract owner authorizes verification entities
- `revoke-verifier` - Contract owner revokes verifier authorization
- `set-proof-validity-period` - Configure verification expiry period
- `submit-proof` - Students submit zero-knowledge proofs
- `verify-credential-proof` - Verifiers validate proofs and record results
- `batch-verify` - Process multiple verifications efficiently

**Read-Only Functions:**
- `get-verification` - Retrieve verification record details
- `get-holder-verifications` - Get all verifications for a credential holder
- `is-authorized-verifier` - Check verifier authorization status
- `get-proof-status` - Check status of submitted proof
- `is-verification-valid` - Validate if verification is still active
- `get-total-verifications` - Total verifications performed
- `get-verifier-info` - Retrieve verifier information
- `get-verifier-stats` - Get verifier statistics (count, organization, status)
- `check-proof-expiry` - Check if verification has expired

## Technical Implementation

### Data Structures

**credential-issuer:**
- Maps for credentials, student-credentials, authorized-issuers, and credential-metadata
- Unique credential ID generation using nonce
- Program hash storage for verification integrity
- Multi-credential support per student (up to 50)

**verification-gate:**
- Maps for authorized-verifiers, verification-records, credential-verifications, proof-submissions
- Configurable proof validity period (default: 1000 blocks)
- Verification history tracking
- Verifier performance metrics

### Security Features

1. **Authorization Controls:** Only contract owner can authorize/revoke issuers and verifiers
2. **Input Validation:** Graduation year checks, degree type validation
3. **Institutional Isolation:** Issuers can only revoke credentials from their own institution
4. **Non-transferable Credentials:** Soulbound to student principal
5. **Time-bound Verifications:** Configurable expiry prevents stale verification misuse

### Error Handling

Both contracts implement comprehensive error codes:
- Authorization errors (owner-only, not-authorized, invalid-issuer)
- Data validation errors (invalid-data, credential-not-found)
- State errors (credential-exists, already-verified, revoked)

## Testing

All contracts have been verified with `clarinet check`:
- ✔ 2 contracts checked
- No syntax errors
- Clean Clarity compilation

## Use Cases

1. **Universities** issue verified academic credentials to graduates
2. **Employers** verify candidate degrees without accessing transcripts
3. **Graduate Schools** confirm undergraduate credentials efficiently
4. **Professional Boards** validate educational requirements for licensing
5. **Alumni Networks** verify alumni status for resource access

## Privacy Preservation

The verification-gate contract enables privacy through:
- Binary verification results (valid/invalid) without detailed data exposure
- Zero-knowledge proof validation without revealing grades
- Selective disclosure of credential attributes
- Time-limited verification sharing

## Configuration

- Proof validity period: 1000 blocks (configurable)
- Maximum credentials per student: 50
- Maximum verifications per holder: 100
- Supported verification types: Configurable string identifiers

## Future Enhancements

- Multi-institution credential aggregation
- Cross-chain verification support
- Credential templates for different degree types
- Automated verification renewal
- Integration with existing student information systems
