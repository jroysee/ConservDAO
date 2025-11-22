# ConservDAO

Natural resource protection voting contract enabling community-driven wildlife management decisions and conservation priority setting via token-weighted governance mechanics.

## Overview

ConservDAO is a decentralized autonomous organization (DAO) smart contract built on the Stacks blockchain using Clarity. It enables stakeholders to participate in conservation decision-making through a token-weighted governance system, where community members can propose, vote on, and execute conservation initiatives for wildlife protection and natural resource management.

## Features

- **Token-Based Governance**: Voting power proportional to governance token holdings
- **Proposal Management**: Create, vote on, and finalize conservation proposals
- **Member Registration**: Track DAO membership and participation
- **Transparent Voting**: On-chain voting with complete transparency
- **Quorum Requirements**: Built-in quorum mechanism (20% of total supply) for proposal validity
- **Voting Period Controls**: Time-bound voting periods (~10 days per proposal)
- **Double-Vote Prevention**: Ensures each member can only vote once per proposal
- **Token Distribution**: Owner-controlled initial token minting and distribution
- **Proposal Execution Tracking**: Mark proposals as executed to track implementation

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Contract Version**: 1.0.0

### Governance Parameters
- **Minimum Tokens for Proposal Creation**: 100 tokens
- **Voting Period**: 1440 blocks (~10 days, assuming 10-minute block times)
- **Quorum Requirement**: 20% of total token supply
- **Vote Weight**: Based on token balance at time of voting

### Token Economics
- **Token Name**: conserv-token
- **Token Type**: Fungible governance token
- **Initial Supply**: Configurable during initialization
- **Minting**: Owner-controlled for initial distribution

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher (for testing)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ConservDAO
```

2. Install dependencies:
```bash
cd ConservDAO_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Initialize the Contract

The contract must be initialized by the owner before use:

```clarity
(contract-call? .ConservDAO initialize u1000000)
```

This mints 1,000,000 governance tokens to the contract owner.

### Register as a Member

```clarity
(contract-call? .ConservDAO register-member)
```

### Create a Conservation Proposal

```clarity
(contract-call? .ConservDAO create-proposal
    "Protect Coastal Wetlands"
    "Allocate resources to preserve 500 acres of coastal wetlands critical for migratory bird species. This includes habitat restoration, monitoring systems, and community education programs."
    "Coastal Wetland Ecosystem - Sector 7B")
```

### Vote on a Proposal

```clarity
;; Vote in favor (true = support)
(contract-call? .ConservDAO vote u1 true)

;; Vote against (false = oppose)
(contract-call? .ConservDAO vote u1 false)
```

### Finalize a Proposal

After the voting period ends:

```clarity
(contract-call? .ConservDAO finalize-proposal u1)
```

### Execute a Passed Proposal

```clarity
(contract-call? .ConservDAO execute-proposal u1)
```

### Transfer Governance Tokens

```clarity
(contract-call? .ConservDAO transfer-tokens u100 tx-sender 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Proposal Details

```clarity
(contract-call? .ConservDAO get-proposal u1)
```

### Check Token Balance

```clarity
(contract-call? .ConservDAO get-token-balance tx-sender)
```

### View Voting Results

```clarity
(contract-call? .ConservDAO get-voting-results u1)
```

## Contract Functions Documentation

### Public Functions

#### initialize
```clarity
(define-public (initialize (initial-supply uint)))
```
Initializes the contract with an initial token supply. Can only be called by the contract owner.

**Parameters:**
- `initial-supply`: Total number of governance tokens to mint

**Returns:** `(response bool uint)`

---

#### register-member
```clarity
(define-public (register-member))
```
Registers the transaction sender as a DAO member.

**Returns:** `(response bool uint)`

---

#### mint-tokens
```clarity
(define-public (mint-tokens (amount uint) (recipient principal)))
```
Mints new governance tokens to a recipient. Owner-only function.

**Parameters:**
- `amount`: Number of tokens to mint
- `recipient`: Principal address to receive tokens

**Returns:** `(response bool uint)`

---

#### transfer-tokens
```clarity
(define-public (transfer-tokens (amount uint) (sender principal) (recipient principal)))
```
Transfers governance tokens between addresses.

**Parameters:**
- `amount`: Number of tokens to transfer
- `sender`: Source address (must be tx-sender)
- `recipient`: Destination address

**Returns:** `(response bool uint)`

---

#### create-proposal
```clarity
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (conservation-target (string-ascii 100))))
```
Creates a new conservation proposal. Requires minimum of 100 tokens.

**Parameters:**
- `title`: Proposal title (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `conservation-target`: Target area or species (max 100 characters)

**Returns:** `(response uint uint)` - Returns proposal ID on success

---

#### vote
```clarity
(define-public (vote (proposal-id uint) (support bool)))
```
Casts a vote on an active proposal. Vote weight equals token balance.

**Parameters:**
- `proposal-id`: ID of the proposal to vote on
- `support`: true for yes, false for no

**Returns:** `(response bool uint)`

---

#### finalize-proposal
```clarity
(define-public (finalize-proposal (proposal-id uint)))
```
Finalizes a proposal after voting period ends. Determines pass/fail based on quorum and vote tally.

**Parameters:**
- `proposal-id`: ID of the proposal to finalize

**Returns:** `(response bool uint)`

---

#### execute-proposal
```clarity
(define-public (execute-proposal (proposal-id uint)))
```
Marks a passed proposal as executed.

**Parameters:**
- `proposal-id`: ID of the proposal to execute

**Returns:** `(response bool uint)`

---

### Read-Only Functions

#### get-proposal
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Returns proposal details including votes, status, and metadata.

---

#### get-vote
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Returns voting details for a specific voter on a proposal.

---

#### get-token-balance
```clarity
(define-read-only (get-token-balance (account principal)))
```
Returns token balance for an account.

---

#### get-total-supply
```clarity
(define-read-only (get-total-supply))
```
Returns total supply of governance tokens.

---

#### get-proposal-count
```clarity
(define-read-only (get-proposal-count))
```
Returns the total number of proposals created.

---

#### is-member
```clarity
(define-read-only (is-member (account principal)))
```
Checks if an account is a registered DAO member.

---

#### get-member
```clarity
(define-read-only (get-member (account principal)))
```
Returns member registration details.

---

#### is-voting-active
```clarity
(define-read-only (is-voting-active (proposal-id uint)))
```
Checks if voting is still active for a proposal.

---

#### get-voting-results
```clarity
(define-read-only (get-voting-results (proposal-id uint)))
```
Returns current voting tallies and status for a proposal.

---

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd ConservDAO_contract
clarinet console
```

2. Initialize the contract:
```clarity
(contract-call? .ConservDAO initialize u1000000)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment:
```bash
clarinet deployments check -p testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Conduct security audit (recommended)

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Initialize the contract with production parameters

5. Distribute initial governance tokens to stakeholders

## Testing

### Run Tests

```bash
cd ConservDAO_contract
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode

```bash
npm run test:watch
```

### Test Structure

Tests are located in `ConservDAO_contract/tests/ConservDAO.test.ts` and use the Vitest framework with Clarinet SDK integration.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Proposal not found |
| u102 | err-already-voted | User has already voted on this proposal |
| u103 | err-proposal-inactive | Proposal is not in active status |
| u104 | err-insufficient-tokens | Insufficient token balance |
| u105 | err-voting-closed | Voting period has ended |
| u106 | err-unauthorized | Unauthorized action |
| u107 | err-invalid-amount | Invalid amount specified |

## Proposal Status Codes

| Code | Status | Description |
|------|--------|-------------|
| u1 | Active | Proposal is open for voting |
| u2 | Passed | Proposal passed and awaiting execution |
| u3 | Rejected | Proposal failed or did not meet quorum |
| u4 | Executed | Proposal has been executed |

## Security Considerations

### Access Control
- **Owner Privileges**: Only the contract owner can initialize the contract and mint new tokens
- **Sender Verification**: Token transfers require sender authorization
- **Vote Protection**: Double-voting prevented through vote mapping

### Voting Integrity
- **Snapshot-Free Design**: Vote weight based on current balance (users should be aware tokens can be transferred before voting ends)
- **Time-Bound Voting**: Proposals have defined start and end blocks
- **Quorum Protection**: Requires 20% participation for proposal validity

### Best Practices
1. **Token Security**: Securely manage private keys for governance token holders
2. **Proposal Review**: Thoroughly review proposals before voting
3. **Quorum Awareness**: Monitor total supply when creating proposals
4. **Voting Timing**: Vote early to ensure participation before period ends
5. **Token Movement**: Be cautious of token transfers during active voting

### Known Limitations
1. **No Vote Delegation**: Users must vote directly; delegation not supported
2. **No Vote Changes**: Votes cannot be changed once cast
3. **Balance-Based Voting**: Vote weight calculated at voting time, not proposal creation
4. **No Proposal Cancellation**: Proposals cannot be cancelled once created
5. **Owner Centralization**: Initial token distribution controlled by contract owner

### Recommended Security Measures
- Conduct thorough code audits before mainnet deployment
- Implement multi-signature controls for owner functions
- Monitor governance token distribution for centralization risks
- Establish clear governance processes and documentation
- Consider implementing time-locks for critical functions
- Regular security reviews of proposal execution processes

## Project Structure

```
ConservDAO/
├── ConservDAO_contract/
│   ├── contracts/
│   │   └── ConservDAO.clar          # Main contract
│   ├── tests/
│   │   └── ConservDAO.test.ts       # Test suite
│   ├── settings/
│   │   ├── Devnet.toml              # Local development config
│   │   ├── Testnet.toml             # Testnet config
│   │   └── Mainnet.toml             # Production config
│   ├── Clarinet.toml                # Clarinet project config
│   ├── package.json                 # Node dependencies
│   ├── tsconfig.json                # TypeScript config
│   └── vitest.config.js             # Test configuration
└── README.md                        # This file
```

## Contributing

Contributions to ConservDAO are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

[Specify License]

## Support

For questions, issues, or contributions:
- Open an issue on GitHub
- Review the Clarity language documentation: https://docs.stacks.co/clarity/
- Join the Stacks community: https://stacks.org/community

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to empower communities in conservation decision-making through transparent, decentralized governance.
