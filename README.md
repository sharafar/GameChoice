# GameChoice

GameChoice is a decentralized voting system smart contract built on the Stacks blockchain using Clarity. It enables gaming communities to create polls, vote on decisions, and manage the voting process with transparent and secure mechanisms.

## Features

- **Decentralized Polling**: Create polls with customizable options and voting durations
- **Secure Voting**: One vote per user with tamper-proof tracking
- **Flexible Options**: Support for up to 10 voting options per poll
- **Time-bound Voting**: Automatic poll expiration based on block height
- **Creator Control**: Poll creators can end polls early when needed
- **Transparent Results**: Real-time vote tracking and result viewing
- **Community Governance**: Perfect for gaming guild decisions, game feature votes, and tournament formats

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

The contract uses three main data structures:
- `polls`: Stores poll metadata and configuration
- `poll-votes`: Tracks votes for each option
- `user-votes`: Prevents double voting and records user choices

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/) - Stacks smart contract development tool
- Node.js (v16 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GameChoice
```

2. Navigate to the contract directory:
```bash
cd GameChoice_contract
```

3. Install dependencies:
```bash
npm install
```

4. Initialize Clarinet (if needed):
```bash
clarinet console
```

## Usage Examples

### Creating a Poll

```clarity
;; Create a poll asking about the next game mode
(contract-call? .GameChoice create-poll 
    "Next Game Mode" 
    "Which game mode should we add next to our server?"
    (list "Battle Royale" "Capture the Flag" "Team Deathmatch" "Survival")
    u1440) ;; ~1 day in blocks (assuming 10-minute blocks)
```

### Voting on a Poll

```clarity
;; Vote for option 0 (Battle Royale) in poll 1
(contract-call? .GameChoice vote u1 u0)
```

### Checking Results

```clarity
;; Get poll details and results
(contract-call? .GameChoice get-poll-results u1)
```

## Contract Functions Documentation

### Public Functions

#### `create-poll`
Creates a new poll with specified parameters.

**Parameters:**
- `title` (string-ascii 100): Poll title
- `description` (string-ascii 500): Detailed description
- `options` (list 10 string-ascii 100): Voting options (max 10)
- `duration-blocks` (uint): Voting duration in blocks

**Returns:** `(ok poll-id)` on success

#### `vote`
Cast a vote on an active poll.

**Parameters:**
- `poll-id` (uint): ID of the poll to vote on
- `option-index` (uint): Index of the chosen option

**Returns:** `(ok true)` on success

**Errors:**
- `u101`: Poll not found
- `u102`: Poll has ended
- `u104`: User already voted
- `u105`: Invalid option index

#### `end-poll`
End a poll early (only creator or contract owner).

**Parameters:**
- `poll-id` (uint): ID of the poll to end

**Returns:** `(ok true)` on success

### Read-Only Functions

#### `get-poll`
Retrieve complete poll information.

**Parameters:**
- `poll-id` (uint): Poll identifier

**Returns:** Poll data object or `none`

#### `get-poll-results`
Get poll results summary.

**Parameters:**
- `poll-id` (uint): Poll identifier

**Returns:** Results summary with title, options, total votes, and status

#### `get-option-votes`
Get vote count for a specific option.

**Parameters:**
- `poll-id` (uint): Poll identifier
- `option-index` (uint): Option index

**Returns:** Vote count (uint)

#### `has-user-voted`
Check if a user has voted on a poll.

**Parameters:**
- `poll-id` (uint): Poll identifier
- `voter` (principal): User's principal

**Returns:** `true` if voted, `false` otherwise

#### `get-user-vote`
Get a user's vote choice for a poll.

**Parameters:**
- `poll-id` (uint): Poll identifier
- `voter` (principal): User's principal

**Returns:** Option index or `none`

#### `get-poll-count`
Get the total number of polls created.

**Returns:** Total poll count (uint)

#### `is-poll-active`
Check if a poll is currently active.

**Parameters:**
- `poll-id` (uint): Poll identifier

**Returns:** `true` if active, `false` otherwise

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract GameChoice contracts/GameChoice.clar
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Testing

Run the test suite:
```bash
npm test
```

The contract includes comprehensive tests covering:
- Poll creation functionality
- Voting mechanisms
- Access control
- Error handling
- Edge cases

## Security Notes

### Security Features
- **Single Vote Guarantee**: Users can only vote once per poll
- **Access Control**: Only poll creators and contract owner can end polls
- **Input Validation**: All inputs are validated for type and range
- **Time-bound Voting**: Polls automatically expire after specified duration

### Best Practices
- Always verify poll details before voting
- Check poll status before attempting to vote
- Monitor block height for poll expiration times
- Validate option indices before voting

### Known Limitations
- Maximum 10 options per poll
- Poll titles limited to 100 characters
- Descriptions limited to 500 characters
- No vote changing mechanism once voted

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new features
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, bug reports, or feature requests, please open an issue on the GitHub repository.

---

**Built with ❤️ for the gaming community on Stacks blockchain**