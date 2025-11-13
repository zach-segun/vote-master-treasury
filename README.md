# VoteMaster Treasury

> Next-Generation Governance Protocol for the Stacks Ecosystem

[![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-blue)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-orange)](https://www.stacks.co/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Overview

VoteMaster Treasury is a revolutionary community treasury management system that redefines decentralized finance governance by combining cutting-edge voting algorithms with robust treasury management. Built specifically for the Stacks ecosystem, this protocol introduces innovative features that solve traditional DAO limitations through advanced democratic governance, sophisticated capital allocation mechanisms, and enterprise-grade security protocols.

## Features

### 🏛️ **Advanced Governance System**

- **Token-Based Voting**: Governance power proportional to staked tokens
- **Proposal Management**: Comprehensive proposal lifecycle from creation to execution
- **Democratic Decision Making**: Transparent voting mechanism with vote tallying
- **Time-Bounded Proposals**: Configurable voting periods (24 hours to 14 days)

### 💰 **Treasury Management**

- **Secure Fund Allocation**: Multi-signature-like approval process
- **Automated Execution**: Self-executing proposals upon approval
- **Treasury Transparency**: Real-time balance and allocation tracking
- **Capital Efficiency**: Optimized fund utilization mechanisms

### 🔒 **Staking & Security**

- **STX Staking**: Secure token staking with lock periods
- **Governance Token Minting**: 1:1 STX to governance token ratio
- **Unlock Mechanisms**: Time-locked staking with configurable periods
- **Comprehensive Error Handling**: 16 distinct error codes for robust operation

### 📊 **Analytics & Monitoring**

- **Protocol Status**: Real-time protocol health monitoring
- **Proposal Analytics**: Detailed proposal tracking and voting statistics
- **Balance Queries**: Comprehensive balance and staking information
- **Historical Data**: Complete audit trail of all governance activities

## Architecture

### Core Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Governance    │    │     Treasury    │    │     Staking     │
│     System      │◄──►│   Management    │◄──►│     System      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Proposal      │    │   Fund          │    │   Token         │
│   Database      │    │   Allocation    │    │   Economics     │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Smart Contract Structure

- **Constants**: Protocol configuration and error codes
- **State Variables**: Core protocol state management
- **Storage Maps**: Efficient data structures for governance, staking, and proposals
- **Utility Functions**: Internal helper functions for security and validation
- **Public Functions**: Main protocol interfaces for users
- **Read-Only Functions**: Query interfaces for frontend integration

## Installation & Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Quick Start

1. **Clone the repository**

   ```bash
   git clone https://github.com/barth-cmd/vote-master-treasury.git
   cd vote-master-treasury
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Run tests**

   ```bash
   clarinet test
   npm test
   ```

4. **Check contract syntax**

   ```bash
   clarinet check
   ```

## Usage

### 1. Protocol Initialization

Only the contract owner can initialize the protocol:

```clarity
(contract-call? .vote-master initialize-protocol)
```

### 2. Staking STX Tokens

Users stake STX to receive governance tokens:

```clarity
(contract-call? .vote-master stake-tokens u1000000) ;; Stake 1 STX
```

### 3. Creating Proposals

Submit funding proposals to the treasury:

```clarity
(contract-call? .vote-master submit-proposal
  "Infrastructure Upgrade"     ;; Title
  u5000000                    ;; Amount (5 STX)
  'SP1234...RECIPIENT         ;; Beneficiary
  u1440                       ;; Duration (10 days)
)
```

### 4. Voting on Proposals

Cast votes on active proposals:

```clarity
(contract-call? .vote-master cast-vote
  u1                          ;; Proposal ID
  true                        ;; Support (true = yes, false = no)
)
```

### 5. Executing Approved Proposals

Execute proposals after voting period ends:

```clarity
(contract-call? .vote-master execute-approved-proposal u1)
```

### 6. Unstaking Tokens

Withdraw staked STX after lock period:

```clarity
(contract-call? .vote-master unstake-tokens u1000000)
```

## API Reference

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `initialize-protocol` | Initializes the protocol | None |
| `stake-tokens` | Stake STX for governance tokens | `stake-amount: uint` |
| `unstake-tokens` | Unstake and withdraw STX | `withdrawal-amount: uint` |
| `submit-proposal` | Create new funding proposal | `title, amount, recipient, duration` |
| `cast-vote` | Vote on a proposal | `proposal-id: uint, support: bool` |
| `execute-approved-proposal` | Execute approved proposal | `proposal-id: uint` |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-governance-balance` | Get user's governance token balance | `(response uint uint)` |
| `get-total-token-supply` | Get total governance token supply | `(response uint uint)` |
| `get-proposal-details` | Get detailed proposal information | `(response (optional proposal) uint)` |
| `get-staking-details` | Get user's staking information | `(response (optional staking-info) uint)` |
| `get-protocol-status` | Get protocol status overview | `(response protocol-status uint)` |

## Configuration

### Protocol Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `MIN_PROPOSAL_DURATION` | 144 blocks | Minimum proposal voting period (≈24 hours) |
| `MAX_PROPOSAL_DURATION` | 20,160 blocks | Maximum proposal voting period (≈14 days) |
| `GOVERNANCE_TOKEN_DECIMALS` | 6 | Standard token decimal places |
| Minimum Stake | 1,000,000 μSTX | Minimum staking amount (1 STX) |
| Lock Duration | 1,440 blocks | Default staking lock period (≈10 days) |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `ERR_OWNER_ONLY` | Operation restricted to contract owner |
| 101 | `ERR_NOT_INITIALIZED` | Protocol not yet initialized |
| 102 | `ERR_ALREADY_INITIALIZED` | Protocol already initialized |
| 103 | `ERR_INSUFFICIENT_BALANCE` | Insufficient token balance |
| 104 | `ERR_INVALID_AMOUNT` | Invalid amount specified |
| 105 | `ERR_UNAUTHORIZED` | Unauthorized operation |
| 106 | `ERR_PROPOSAL_NOT_FOUND` | Proposal does not exist |
| 107 | `ERR_PROPOSAL_EXPIRED` | Proposal voting period ended |
| 108 | `ERR_ALREADY_VOTED` | User already voted on proposal |
| 109 | `ERR_BELOW_MINIMUM` | Amount below minimum threshold |
| 110 | `ERR_LOCKED_PERIOD` | Tokens still in lock period |
| 111 | `ERR_TRANSFER_FAILED` | Token transfer failed |
| 112 | `ERR_INVALID_DURATION` | Invalid proposal duration |
| 113 | `ERR_ZERO_AMOUNT` | Zero amount not allowed |
| 114 | `ERR_INVALID_TARGET` | Invalid target address |
| 115 | `ERR_INVALID_DESCRIPTION` | Invalid proposal description |

## Testing

The project includes comprehensive test coverage:

```bash
# Run Clarinet tests
clarinet test

# Run JavaScript/TypeScript tests
npm test

# Run specific test file
npm test -- vote-master.test.ts
```

### Test Coverage

- ✅ Protocol initialization
- ✅ Staking and unstaking mechanisms
- ✅ Proposal creation and validation
- ✅ Voting system functionality
- ✅ Proposal execution logic
- ✅ Error handling scenarios
- ✅ Edge cases and boundary conditions

## Security Considerations

### Access Control

- Owner-only functions protected by `verify-contract-owner`
- User authorization based on governance token ownership
- Proposal execution requires majority approval

### Economic Security

- Minimum staking requirements prevent spam
- Time-locked staking prevents flash loan attacks
- Proportional voting power based on stake commitment

### Operational Security

- Comprehensive input validation
- Safe arithmetic operations
- Graceful error handling with descriptive error codes

## Deployment

### Testnet Deployment

```bash
clarinet publish --testnet
```

### Mainnet Deployment

```bash
clarinet publish --mainnet
```

## Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Setup

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Make your changes and add tests
4. Run the test suite: `npm test && clarinet test`
5. Commit your changes: `git commit -m 'Add amazing feature'`
6. Push to the branch: `git push origin feature/amazing-feature`
7. Open a Pull Request

## Roadmap

- [ ] **Phase 1**: Core governance and treasury functionality ✅
- [ ] **Phase 2**: Advanced voting mechanisms (quadratic voting, delegation)
- [ ] **Phase 3**: Multi-asset treasury support
- [ ] **Phase 4**: Cross-chain governance integration
- [ ] **Phase 5**: DAO tooling and analytics dashboard

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with ❤️ for the Stacks ecosystem
- Inspired by leading DAO governance protocols
- Community-driven development approach

---

**VoteMaster Treasury** - Empowering decentralized communities through advanced governance technology.
