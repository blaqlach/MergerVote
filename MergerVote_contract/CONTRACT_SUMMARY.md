# MergerVote Smart Contract

## Overview
MergerVote is a decentralized M&A (Mergers & Acquisitions) consensus protocol built on the Stacks blockchain using Clarity. It enables stakeholders to propose and vote on corporate restructuring decisions in a transparent and immutable manner.

## Key Features

### 1. **Stakeholder Management**
- Contract owner can assign voting power to stakeholders
- Voting power is weighted (not one-person-one-vote)
- Total voting power is tracked automatically

### 2. **Proposal System**
- Any stakeholder with voting power can create proposals
- Each proposal includes:
  - Title and description
  - Target company name
  - Proposed transaction value
  - Voting period (in blocks)
  
### 3. **Voting Mechanism**
- Weighted voting based on stakeholder power
- Binary votes (for/against)
- One vote per stakeholder per proposal
- Votes cannot be changed once cast
- Voting only during active period

### 4. **Quorum & Execution**
- Minimum 30% quorum required
- Proposals pass if votes-for > votes-against
- Execution only after voting period ends
- Prevents double execution

## Public Functions

### `set-stakeholder-power`
```clarity
(set-stakeholder-power (stakeholder principal) (power uint))
```
**Access:** Contract owner only
**Purpose:** Assign or update voting power for a stakeholder

### `create-proposal`
```clarity
(create-proposal 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-company (string-ascii 100))
  (proposed-value uint)
  (duration-blocks uint))
```
**Access:** Any stakeholder with voting power
**Purpose:** Create a new M&A proposal
**Returns:** Proposal ID

### `cast-vote`
```clarity
(cast-vote (proposal-id uint) (vote-for bool))
```
**Access:** Any stakeholder with voting power
**Purpose:** Vote on an active proposal
**Parameters:** 
- `vote-for`: true for approval, false for rejection

### `execute-proposal`
```clarity
(execute-proposal (proposal-id uint))
```
**Access:** Anyone (after voting period ends)
**Purpose:** Execute a passed proposal that met quorum
**Validates:**
- Voting period ended
- Not already executed
- Quorum reached (30%+)
- More votes for than against

## Read-Only Functions

- `get-proposal`: Get full proposal details
- `get-voting-power`: Check a stakeholder's voting power
- `get-vote`: See how someone voted on a proposal
- `get-total-voting-power`: Total voting power in system
- `get-proposal-count`: Number of proposals created
- `is-proposal-active`: Check if proposal is currently active
- `get-proposal-status`: Get comprehensive proposal status including vote counts and quorum

## Error Codes

- `u100`: Not authorized
- `u101`: Proposal not found
- `u102`: Proposal expired
- `u103`: Proposal not active
- `u104`: Already voted
- `u105`: Invalid voting power
- `u106`: Proposal already executed
- `u107`: Quorum not reached
- `u108`: Proposal did not pass

## Usage Example

1. **Setup (Owner):**
   ```clarity
   (contract-call? .MergerVote set-stakeholder-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000)
   (contract-call? .MergerVote set-stakeholder-power 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG u2000)
   ```

2. **Create Proposal:**
   ```clarity
   (contract-call? .MergerVote create-proposal 
     "Acquire TechCorp"
     "Proposal to acquire TechCorp for strategic expansion"
     "TechCorp Inc"
     u50000000
     u144) ;; ~1 day in blocks
   ```

3. **Vote:**
   ```clarity
   (contract-call? .MergerVote cast-vote u1 true)
   ```

4. **Execute:**
   ```clarity
   (contract-call? .MergerVote execute-proposal u1)
   ```

## Security Features

- ✅ Owner-only stakeholder management
- ✅ Voting power validation
- ✅ Prevents double voting
- ✅ Time-bound voting periods
- ✅ Quorum requirements
- ✅ Execute-once protection
- ✅ Immutable vote records

## Compilation Status
✅ Contract compiles successfully with Clarity version 3
⚠️ 7 warnings (expected - related to unchecked user input)

## Next Steps
- Write comprehensive unit tests
- Consider adding proposal cancellation functionality
- Implement delegation mechanism for voting power
- Add events/logging for better tracking
