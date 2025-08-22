# ArcadeTokens 🎮

ArcadeTokens is a Clarity smart contract built for the Stacks blockchain that enables gaming centers to reward customers with tokens for visits and spending. The contract provides a decentralized loyalty program where gaming centers can mint reward tokens to incentivize customer engagement.

## Features

- **Visit Rewards**: Customers earn 1 ARCD token per visit to registered gaming centers (once per day per center)
- **Spending Rewards**: Customers earn 100 micro-tokens per STX spent at gaming centers
- **Gaming Center Management**: Contract owner can register/unregister authorized gaming centers
- **Anti-Abuse Protection**: Daily visit limits prevent reward farming
- **Token Management**: Full fungible token functionality with transfer and burn capabilities
- **Reward Tracking**: Comprehensive tracking of user and gaming center reward distributions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Token Standard**: Fungible Token (compatible with potential SIP-010 compliance)
- **Token Details**:
  - Name: ArcadeTokens
  - Symbol: ARCD
  - Decimals: 6
  - Total Supply: Dynamic (increases with rewards)

## Contract Architecture

### Core Components

1. **Fungible Token**: `arcade-token` - The main reward token
2. **Gaming Center Registry**: Whitelist of authorized reward distributors
3. **Visit Tracking**: Daily visit limits per user per gaming center
4. **Reward Tracking**: Comprehensive reward distribution analytics

### Reward Rates

- **Visit Reward**: 1,000,000 micro-tokens (1 ARCD) per visit
- **Spending Reward**: 100 micro-tokens per STX spent

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js and npm (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ArcadeTokens
```

2. Navigate to the contract directory:
```bash
cd ArcadeTokens_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### For Contract Owner

#### Register a Gaming Center
```clarity
(contract-call? .ArcadeTokens register-gaming-center 'SP1XXXXXXXXXXXXXXXXXXXXXXXXX)
```

#### Unregister a Gaming Center
```clarity
(contract-call? .ArcadeTokens unregister-gaming-center 'SP1XXXXXXXXXXXXXXXXXXXXXXXXX)
```

#### Set Token URI
```clarity
(contract-call? .ArcadeTokens set-token-uri "https://example.com/token-metadata.json")
```

### For Gaming Centers

#### Reward a Customer Visit
```clarity
(contract-call? .ArcadeTokens reward-visit 'SP2XXXXXXXXXXXXXXXXXXXXXXXXX)
```

#### Reward Customer Spending
```clarity
;; Reward for 5 STX spent (5000000 micro-STX)
(contract-call? .ArcadeTokens reward-spending 'SP2XXXXXXXXXXXXXXXXXXXXXXXXX u5000000)
```

### For Users

#### Transfer Tokens
```clarity
(contract-call? .ArcadeTokens transfer u1000000 tx-sender 'SP3XXXXXXXXXXXXXXXXXXXXXXXXX none)
```

#### Burn Tokens
```clarity
(contract-call? .ArcadeTokens burn u500000 tx-sender)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions
- `register-gaming-center(gaming-center: principal)` - Register a new gaming center (owner only)
- `unregister-gaming-center(gaming-center: principal)` - Remove a gaming center (owner only)
- `set-token-uri(value: string-utf8)` - Set token metadata URI (owner only)

#### Reward Functions
- `reward-visit(user: principal)` - Reward user for visiting (gaming centers only)
- `reward-spending(user: principal, amount-spent: uint)` - Reward user for spending (gaming centers only)

#### Token Functions
- `transfer(amount: uint, from: principal, to: principal, memo: optional buff)` - Transfer tokens
- `burn(amount: uint, owner: principal)` - Burn tokens

### Read-Only Functions

#### Token Information
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol
- `get-decimals()` - Returns token decimals
- `get-balance(who: principal)` - Get token balance
- `get-total-supply()` - Get total token supply
- `get-token-uri()` - Get token metadata URI

#### Gaming Center & Reward Queries
- `is-gaming-center(who: principal)` - Check if address is registered gaming center
- `get-user-rewards(user: principal)` - Get total rewards earned by user
- `get-gaming-center-rewards(gaming-center: principal)` - Get total rewards distributed by gaming center
- `has-visited-today(user: principal, gaming-center: principal)` - Check if user visited today
- `get-current-day()` - Get current day number (block-height based)

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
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
2. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- **Contract Owner**: Can register/unregister gaming centers and set token URI
- **Gaming Centers**: Can distribute visit and spending rewards
- **Users**: Can transfer and burn their own tokens

### Anti-Abuse Mechanisms
- **Daily Visit Limits**: Prevents users from claiming multiple visit rewards per day per gaming center
- **Amount Validation**: Ensures positive amounts for transfers and rewards
- **Authorization Checks**: Only registered gaming centers can distribute rewards

### Potential Security Considerations

1. **Gaming Center Trust**: Gaming centers have the ability to mint unlimited tokens for spending rewards - choose trusted partners
2. **Block Height Dependency**: Daily calculations use block height approximation (144 blocks/day)
3. **No Withdrawal Mechanism**: Contract owner cannot withdraw or pause the contract once deployed

## Error Codes

- `u100` - Owner only operation
- `u101` - Not token owner
- `u102` - Insufficient balance
- `u103` - Invalid amount (must be > 0)
- `u104` - Gaming center not registered
- `u105` - Gaming center already registered
- `u106` - Visit already rewarded today

## Testing

Run the test suite:
```bash
npm test
```

Tests cover:
- Contract deployment
- Gaming center registration/unregistration
- Visit and spending reward mechanics
- Token transfer and burn functionality
- Anti-abuse protection
- Error conditions

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For support, please open an issue in the GitHub repository or contact the development team.

---

**Note**: This contract is designed for gaming centers and arcade businesses looking to implement a blockchain-based loyalty program. Ensure proper testing before mainnet deployment.