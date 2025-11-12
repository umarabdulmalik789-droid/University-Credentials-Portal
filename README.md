# University Credentials Portal

A blockchain-based system for issuing and verifying university credentials with privacy-preserving proofs. This project enables universities to mint soulbound credentials and allows verifiers to check degree status without revealing sensitive information like grades.

## Overview

The University Credentials Portal leverages blockchain technology to create verifiable, tamper-proof academic credentials. The system ensures data integrity while maintaining privacy through zero-knowledge proofs.

## Features

- **Soulbound Credentials**: Non-transferable academic credentials tied to student identities
- **Privacy-Preserving Verification**: Verify degree status without exposing grades or detailed academic records
- **Immutable Record**: Blockchain-based storage ensures credentials cannot be altered or forged
- **Zero-Knowledge Proofs**: Prove academic qualifications without revealing underlying data

## Architecture

### Smart Contracts

#### credential-issuer
Responsible for minting soulbound credentials with embedded program metadata. This contract:
- Issues credentials to verified students
- Stores program information (degree type, major, institution)
- Ensures credentials are non-transferable
- Maintains credential authenticity

#### verification-gate
Handles verification of credentials using zero-knowledge proofs. This contract:
- Validates zk-proofs for degree status
- Confirms credential authenticity without exposing grades
- Provides binary verification results
- Protects student privacy during verification

## Use Cases

1. **Employment Verification**: Employers can verify candidate degrees without accessing transcripts
2. **Graduate School Applications**: Institutions can confirm undergraduate credentials efficiently
3. **Professional Licensing**: Licensing boards can verify educational requirements
4. **Alumni Networks**: Universities can verify alumni status for access to resources

## Technical Stack

- **Blockchain Platform**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
git clone https://github.com/umarabdulmalik789-droid/University-Credentials-Portal.git
cd University-Credentials-Portal
npm install
```

### Running Tests

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

## Project Structure

```
University-Credentials-Portal/
├── contracts/
│   ├── credential-issuer.clar
│   └── verification-gate.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

## Security Considerations

- Credentials are soulbound and cannot be transferred
- Zero-knowledge proofs ensure privacy
- Only authorized issuers can mint credentials
- Verification does not expose sensitive academic data

## Future Enhancements

- Multi-institution support
- Credential revocation mechanisms
- Advanced privacy features
- Integration with existing student information systems

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.
