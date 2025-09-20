# DelegateVote

DelegateVote is a proxy voting solution enabling remote shareholder participation in corporate decisions on the Stacks blockchain. This smart contract allows shareholders to delegate their voting power to trusted proxies and enables secure, transparent voting on corporate proposals.

## Features

- **Shareholder Registration**: Register shareholders with their allocated share counts
- **Proxy Delegation**: Shareholders can delegate their voting power to trusted representatives
- **Proposal Creation**: Create corporate proposals with customizable voting periods
- **Secure Voting**: Vote on proposals with automatic vote tallying and duplicate prevention
- **Delegation Management**: Add or remove proxy delegations at any time
- **Vote Tracking**: Complete audit trail of all votes and delegations
- **Proposal Execution**: Mark proposals as executed after voting period ends
- **Real-time Results**: Query voting results and proposal status at any time

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Project Structure

```
DelegateVote_contract/
├── contracts/
│   └── DelegateVote.clar      # Main smart contract
├── tests/
│   └── DelegateVote.test.ts   # Test suite
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml              # Project configuration
└── package.json
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js (v16 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DelegateVote
```

2. Navigate to the contract directory:
```bash
cd DelegateVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Deploy Contract

```bash
clarinet deploy --testnet
```

### Register Shareholders

Only the contract owner can register shareholders:

```clarity
;; Register a shareholder with 1000 shares
(contract-call? .DelegateVote register-shareholder 'SP1234567890ABCDEF 1000)
```

### Delegate Voting Power

Shareholders can delegate their voting power to a proxy:

```clarity
;; Delegate voting power to a proxy address
(contract-call? .DelegateVote delegate-vote 'SP0987654321FEDCBA)
```

### Create Proposals

Only the contract owner can create proposals:

```clarity
;; Create a proposal with a 1440 block voting period (~10 days)
(contract-call? .DelegateVote create-proposal
    "Board Member Election"
    "Vote to elect new board member John Doe"
    u1440)
```

### Vote on Proposals

Registered shareholders (or their proxies) can vote:

```clarity
;; Vote in favor of proposal ID 1
(contract-call? .DelegateVote vote u1 true)

;; Vote against proposal ID 1
(contract-call? .DelegateVote vote u1 false)
```

### Remove Delegation

Shareholders can remove delegation to vote directly:

```clarity
(contract-call? .DelegateVote remove-delegation)
```

## Contract Functions

### Public Functions

#### `register-shareholder`
- **Description**: Register a new shareholder with allocated shares
- **Access**: Contract owner only
- **Parameters**: `shareholder` (principal), `shares` (uint)
- **Returns**: `(response bool uint)`

#### `delegate-vote`
- **Description**: Delegate voting power to a proxy
- **Access**: Registered shareholders only
- **Parameters**: `proxy` (principal)
- **Returns**: `(response bool uint)`

#### `remove-delegation`
- **Description**: Remove existing proxy delegation
- **Access**: Registered shareholders only
- **Parameters**: None
- **Returns**: `(response bool uint)`

#### `create-proposal`
- **Description**: Create a new voting proposal
- **Access**: Contract owner only
- **Parameters**: `title` (string-ascii 100), `description` (string-ascii 500), `voting-period` (uint)
- **Returns**: `(response uint uint)`

#### `vote`
- **Description**: Cast a vote on a proposal
- **Access**: Shareholders with voting power
- **Parameters**: `proposal-id` (uint), `vote-for` (bool)
- **Returns**: `(response bool uint)`

#### `execute-proposal`
- **Description**: Mark a proposal as executed after voting ends
- **Access**: Contract owner only
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-shareholder-info`
- **Description**: Get shareholder's share count
- **Parameters**: `shareholder` (principal)
- **Returns**: `(optional uint)`

#### `get-delegation`
- **Description**: Get shareholder's proxy delegation
- **Parameters**: `shareholder` (principal)
- **Returns**: `(optional principal)`

#### `get-proposal`
- **Description**: Get proposal details
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(optional {title: string-ascii 100, description: string-ascii 500, end-block: uint, for-votes: uint, against-votes: uint, executed: bool})`

#### `get-vote`
- **Description**: Get vote information for a specific voter and proposal
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `(optional {vote-type: bool, shares-used: uint})`

#### `get-voting-power`
- **Description**: Get effective voting power for an address
- **Parameters**: `voter` (principal)
- **Returns**: `uint`

#### `get-proposal-results`
- **Description**: Get comprehensive proposal results
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(optional {proposal-id: uint, for-votes: uint, against-votes: uint, total-votes: uint, passed: bool, ended: bool})`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Caller not authorized for this action |
| 101 | ERR-PROPOSAL-NOT-FOUND | Proposal ID does not exist |
| 102 | ERR-VOTING-ENDED | Voting period has ended |
| 103 | ERR-ALREADY-VOTED | Voter has already cast vote |
| 104 | ERR-INVALID-PROXY | Invalid proxy address |
| 105 | ERR-SELF-DELEGATION | Cannot delegate to self |
| 106 | ERR-PROPOSAL-ACTIVE | Proposal is still active |
| 107 | ERR-INSUFFICIENT-SHARES | Insufficient share count |

## Testing

Run the test suite:

```bash
clarinet test
```

Run tests with coverage:

```bash
npm test
```

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Register initial shareholders using `register-shareholder`
2. Create first proposal using `create-proposal`
3. Test voting functionality with registered shareholders

## Security Considerations

### Access Control
- Only contract owner can register shareholders and create proposals
- Only registered shareholders can delegate votes or vote directly
- Self-delegation is prevented

### Vote Integrity
- Duplicate voting is prevented through existing vote checks
- Vote counts are accurately maintained in proposal state
- Voting is only allowed during active proposal periods

### Delegation Security
- Shareholders can change or remove delegations at any time
- Delegated shareholders cannot vote directly (voting power is 0)
- Clear separation between direct and proxy voting power

### Known Limitations
- Proxy voting power calculation is simplified in current implementation
- No batch operations for gas optimization
- No vote weight validation beyond basic share ownership

### Recommendations
- Implement comprehensive proxy power calculation for production use
- Add emergency pause functionality
- Consider implementing time-locked proposals for critical decisions
- Add proposal category classifications
- Implement proposal amendment mechanisms

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For technical support or questions about the DelegateVote smart contract, please open an issue in the repository or contact the development team.