# MergerVote

A decentralized M&A consensus protocol for corporate restructuring decisions built on the Stacks blockchain using Clarity smart contracts.

## Overview

MergerVote enables stakeholders to propose and vote on merger and acquisition proposals in a transparent, immutable, and decentralized manner. The protocol implements weighted voting, quorum requirements, and time-bound voting periods to ensure fair and efficient corporate decision-making.

## Features

- **Weighted Voting System**: Stakeholders receive voting power proportional to their stake in the organization
- **Proposal Management**: Create detailed M&A proposals with target company information and proposed transaction values
- **Time-Bound Voting**: Proposals have defined voting periods measured in blockchain blocks
- **Quorum Requirements**: Minimum 30% participation required for proposal execution
- **One-Vote-Per-Stakeholder**: Prevents vote manipulation and ensures fair participation
- **Immutable Vote Records**: All votes are permanently recorded on the blockchain
- **Execute-Once Protection**: Prevents duplicate execution of passed proposals
- **Transparent Status Tracking**: Real-time proposal status with vote counts and quorum calculations

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity (Version 3)
- **Minimum Quorum**: 30% of total voting power
- **Vote Types**: Binary (For/Against)
- **Title Length**: Up to 100 ASCII characters
- **Description Length**: Up to 500 ASCII characters
- **Target Company Name**: Up to 100 ASCII characters

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MergerVote
```

2. Install dependencies:
```bash
cd MergerVote_contract
npm install
```

3. Verify contract compilation:
```bash
clarinet check
```

## Usage Examples

### 1. Setting Up Stakeholders (Contract Owner Only)

```clarity
;; Assign voting power to stakeholder Alice
(contract-call? .MergerVote set-stakeholder-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000)

;; Assign voting power to stakeholder Bob
(contract-call? .MergerVote set-stakeholder-power 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG u2000)

;; Update existing stakeholder's voting power
(contract-call? .MergerVote set-stakeholder-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1500)
```

### 2. Creating a Proposal

```clarity
;; Create a merger proposal
(contract-call? .MergerVote create-proposal
  "Acquire TechCorp"
  "Strategic acquisition of TechCorp to expand our technology capabilities and market presence"
  "TechCorp Inc"
  u50000000  ;; Proposed value: 50,000,000 micro-STX
  u144)      ;; Duration: ~1 day (assuming 10 min blocks)
```

### 3. Voting on a Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .MergerVote cast-vote u1 true)

;; Vote against proposal #1
(contract-call? .MergerVote cast-vote u1 false)
```

### 4. Checking Proposal Status

```clarity
;; Get full proposal details
(contract-call? .MergerVote get-proposal u1)

;; Get proposal status with vote counts
(contract-call? .MergerVote get-proposal-status u1)

;; Check if proposal is active
(contract-call? .MergerVote is-proposal-active u1)
```

### 5. Executing a Passed Proposal

```clarity
;; Execute proposal after voting period ends
(contract-call? .MergerVote execute-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### `set-stakeholder-power`
```clarity
(set-stakeholder-power (stakeholder principal) (power uint))
```
**Access**: Contract owner only
**Purpose**: Assign or update voting power for a stakeholder
**Parameters**:
- `stakeholder`: Principal address of the stakeholder
- `power`: Voting power to assign (must be greater than 0)

**Returns**: `(ok true)` on success
**Errors**:
- `ERR_NOT_AUTHORIZED` (u100): Caller is not the contract owner
- `ERR_INVALID_VOTING_POWER` (u105): Power is zero or invalid

---

#### `create-proposal`
```clarity
(create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-company (string-ascii 100))
  (proposed-value uint)
  (duration-blocks uint))
```
**Access**: Any stakeholder with voting power
**Purpose**: Create a new M&A proposal
**Parameters**:
- `title`: Short title for the proposal (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `target-company`: Name of the target company
- `proposed-value`: Proposed transaction value in micro-STX
- `duration-blocks`: Number of blocks the voting period will last

**Returns**: `(ok proposal-id)` with the new proposal ID
**Errors**:
- `ERR_NOT_AUTHORIZED` (u100): Sender has no voting power

---

#### `cast-vote`
```clarity
(cast-vote (proposal-id uint) (vote-for bool))
```
**Access**: Any stakeholder with voting power
**Purpose**: Cast a vote on an active proposal
**Parameters**:
- `proposal-id`: ID of the proposal to vote on
- `vote-for`: `true` to vote in favor, `false` to vote against

**Returns**: `(ok true)` on success
**Errors**:
- `ERR_PROPOSAL_NOT_FOUND` (u101): Proposal does not exist
- `ERR_NOT_AUTHORIZED` (u100): Sender has no voting power
- `ERR_PROPOSAL_NOT_ACTIVE` (u103): Voting has not started yet
- `ERR_PROPOSAL_EXPIRED` (u102): Voting period has ended
- `ERR_ALREADY_VOTED` (u104): Sender has already voted on this proposal

---

#### `execute-proposal`
```clarity
(execute-proposal (proposal-id uint))
```
**Access**: Anyone (after voting period ends)
**Purpose**: Execute a proposal that has passed all requirements
**Parameters**:
- `proposal-id`: ID of the proposal to execute

**Returns**: `(ok true)` on success
**Errors**:
- `ERR_PROPOSAL_NOT_FOUND` (u101): Proposal does not exist
- `ERR_PROPOSAL_NOT_ACTIVE` (u103): Voting period has not ended yet
- `ERR_PROPOSAL_ALREADY_EXECUTED` (u106): Proposal was already executed
- `ERR_QUORUM_NOT_REACHED` (u107): Less than 30% of voting power participated
- `ERR_PROPOSAL_NOT_PASSED` (u108): More votes against than for

---

### Read-Only Functions

#### `get-proposal`
```clarity
(get-proposal (proposal-id uint))
```
Returns the complete proposal data including proposer, title, description, target company, proposed value, vote counts, block range, and execution status.

---

#### `get-voting-power`
```clarity
(get-voting-power (stakeholder principal))
```
Returns the voting power assigned to a specific stakeholder. Returns `u0` if the stakeholder has no voting power.

---

#### `get-vote`
```clarity
(get-vote (proposal-id uint) (voter principal))
```
Returns how a specific voter voted on a proposal, including their vote choice and the voting power they used.

---

#### `get-total-voting-power`
```clarity
(get-total-voting-power)
```
Returns the total voting power in the system across all stakeholders.

---

#### `get-proposal-count`
```clarity
(get-proposal-count)
```
Returns the total number of proposals created.

---

#### `is-proposal-active`
```clarity
(is-proposal-active (proposal-id uint))
```
Returns `true` if the proposal is currently in its voting period and has not been executed.

---

#### `get-proposal-status`
```clarity
(get-proposal-status (proposal-id uint))
```
Returns comprehensive status information including:
- Active status
- Execution status
- Pass/fail status
- Vote counts (for/against)
- Total votes cast
- Whether quorum has been reached
- Quorum requirement threshold

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR_NOT_AUTHORIZED` | Caller lacks required authorization or voting power |
| u101 | `ERR_PROPOSAL_NOT_FOUND` | Proposal ID does not exist |
| u102 | `ERR_PROPOSAL_EXPIRED` | Voting period has ended |
| u103 | `ERR_PROPOSAL_NOT_ACTIVE` | Proposal is not in active voting period |
| u104 | `ERR_ALREADY_VOTED` | Stakeholder has already cast a vote on this proposal |
| u105 | `ERR_INVALID_VOTING_POWER` | Voting power value is invalid (zero or negative) |
| u106 | `ERR_PROPOSAL_ALREADY_EXECUTED` | Proposal has already been executed |
| u107 | `ERR_QUORUM_NOT_REACHED` | Less than 30% of total voting power participated |
| u108 | `ERR_PROPOSAL_NOT_PASSED` | Proposal failed (more against than for votes) |

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
(contract-call? .MergerVote set-stakeholder-power tx-sender u1000)
```

### Testnet Deployment

1. Configure your testnet account in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments get-status --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment settings

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

**Important**: Mainnet deployments are irreversible. Ensure all testing is complete before deploying.

## Testing

### Run Unit Tests

```bash
npm test
```

### Run Tests with Coverage Report

```bash
npm run test:report
```

### Watch Mode for Development

```bash
npm run test:watch
```

## Security Notes

### Security Features

- **Owner-Only Administration**: Only the contract deployer can assign or modify stakeholder voting power
- **Voting Power Validation**: System validates that voters have assigned power before accepting votes
- **Double-Vote Prevention**: Each stakeholder can only vote once per proposal
- **Time-Bound Security**: Proposals have strict start and end times enforced at the blockchain level
- **Quorum Enforcement**: Prevents execution of proposals with insufficient participation
- **Execute-Once Protection**: Proposals cannot be executed multiple times
- **Immutable Records**: All votes and proposals are permanently stored on-chain

### Best Practices

1. **Voting Power Distribution**: Carefully consider the distribution of voting power to ensure no single stakeholder has excessive control
2. **Proposal Duration**: Set appropriate voting periods that allow sufficient time for stakeholder participation
3. **Quorum Settings**: The 30% minimum quorum is hardcoded; consider if this is appropriate for your use case
4. **Regular Audits**: Monitor proposal creation and voting patterns for unusual activity
5. **Off-Chain Coordination**: Use off-chain discussion and coordination before creating proposals to ensure stakeholder alignment

### Known Limitations

- Voting power cannot be reduced once assigned (only increased)
- No mechanism for proposal cancellation or modification after creation
- No vote delegation or proxy voting
- Contract owner has centralized control over voting power assignments
- No built-in dispute resolution mechanism

### Recommendations for Production Use

1. Conduct a professional security audit before mainnet deployment
2. Implement governance mechanisms for contract ownership transfer or upgrades
3. Consider implementing time-locks for critical operations
4. Establish clear procedures for stakeholder onboarding and voting power allocation
5. Document all governance decisions and maintain transparency with stakeholders
6. Consider implementing emergency pause functionality for critical issues
7. Maintain off-chain documentation of all M&A proposals and outcomes

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the project repository.

---

**Version**: 1.0.0
**Contract Status**: Compiled Successfully (Clarity v3)
**Blockchain**: Stacks
