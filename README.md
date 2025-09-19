# GameFiRevenue

GameFiRevenue is a sophisticated synthetic assets smart contract providing gaming metaverse and play-to-earn economy exposure built on the Stacks blockchain using Clarity.

## 🎮 Overview

GameFiRevenue enables the creation and trading of synthetic gaming assets while providing a comprehensive revenue distribution mechanism for play-to-earn gaming economies. The contract manages fungible tokens, synthetic assets, and automated revenue sharing systems.

## ✨ Features

- **Fungible Token Management**: Native GameFi Revenue Token (GFR) with 6 decimal precision
- **Synthetic Asset Creation**: Create and manage gaming-related synthetic assets
- **Asset Trading**: Buy and sell synthetic assets using GFR tokens
- **Revenue Distribution**: Automated revenue sharing among token holders
- **Play-to-Earn Rewards**: Mint tokens as rewards for gaming achievements
- **Access Control**: Owner-controlled minting and authorized minter system
- **Price Management**: Asset creators can update their asset prices
- **Portfolio Tracking**: Track user asset holdings and balances

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Token Symbol**: GFR
- **Token Name**: GameFi Revenue Token
- **Decimals**: 6
- **Initial Supply**: 1,000,000 tokens

## 📁 Project Structure

```
GameFiRevenue_contract/
├── contracts/
│   └── GameFiRevenue.clar     # Main smart contract
├── tests/                     # Unit tests (Vitest + Clarinet SDK)
├── Clarinet.toml             # Clarinet configuration
└── package.json              # Node.js dependencies
```

## 🚀 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GameFiRevenue
```

2. Install dependencies:
```bash
cd GameFiRevenue_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Watch mode for development:
```bash
npm run test:watch
```

## 📖 Usage Examples

### Deploy Contract

```bash
clarinet deploy --testnet
```

### Basic Token Operations

```clarity
;; Get token balance
(contract-call? .GameFiRevenue get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Transfer tokens
(contract-call? .GameFiRevenue transfer u1000000 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG none)
```

### Synthetic Asset Management

```clarity
;; Create a new synthetic asset
(contract-call? .GameFiRevenue create-synthetic-asset
    "Dragon Sword NFT"
    "DRAG"
    u5000000  ;; 5 GFR price
    u1000     ;; Supply
)

;; Buy synthetic asset
(contract-call? .GameFiRevenue buy-synthetic-asset u1 u10)

;; Sell synthetic asset
(contract-call? .GameFiRevenue sell-synthetic-asset u1 u5)

;; Update asset price (creator only)
(contract-call? .GameFiRevenue update-asset-price u1 u6000000)
```

### Play-to-Earn Rewards

```clarity
;; Authorize a game contract as minter
(contract-call? .GameFiRevenue authorize-minter 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Award play-to-earn tokens
(contract-call? .GameFiRevenue add-play-to-earn-reward
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u100000  ;; 0.1 GFR reward
)
```

## 📚 Contract Functions Documentation

### Public Functions

#### Token Management
- `mint-tokens(amount, recipient)` - Mint new tokens (owner only)
- `transfer(amount, sender, recipient, memo)` - Transfer tokens between accounts

#### Synthetic Assets
- `create-synthetic-asset(name, symbol, initial-price, supply)` - Create new synthetic asset
- `buy-synthetic-asset(asset-id, amount)` - Purchase synthetic assets with GFR
- `sell-synthetic-asset(asset-id, amount)` - Sell synthetic assets for GFR
- `update-asset-price(asset-id, new-price)` - Update asset price (creator only)

#### Revenue & Rewards
- `distribute-revenue(recipients, amounts)` - Distribute revenue to holders (owner only)
- `add-play-to-earn-reward(player, amount)` - Award P2E tokens (authorized minters)

#### Access Control
- `authorize-minter(minter)` - Grant minting permissions (owner only)
- `revoke-minter(minter)` - Revoke minting permissions (owner only)

### Read-Only Functions

#### Token Information
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol
- `get-decimals()` - Returns decimal precision
- `get-balance(who)` - Get account balance
- `get-total-supply()` - Get total token supply
- `get-token-uri()` - Get token metadata URI

#### Asset Information
- `get-synthetic-asset(asset-id)` - Get asset details
- `get-asset-balance(user, asset-id)` - Get user's asset balance
- `get-user-assets(user)` - Get user's asset portfolio
- `get-revenue-pool()` - Get current revenue pool size
- `is-authorized-minter(minter)` - Check minter authorization

## 🚢 Deployment Guide

### Testnet Deployment

1. Configure Clarinet.toml with your testnet settings
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Update configuration for mainnet
2. Deploy with production settings:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Verify contract deployment
2. Authorize necessary minter contracts
3. Create initial synthetic assets
4. Set up revenue distribution mechanisms

## 🔒 Security Notes

### Access Controls
- **Owner-only functions**: Minting, revenue distribution, minter authorization
- **Creator permissions**: Asset price updates restricted to asset creators
- **Authorized minters**: P2E rewards require explicit authorization

### Financial Security
- **Balance checks**: All transfers verify sufficient balances
- **Overflow protection**: Arithmetic operations include safety checks
- **Asset validation**: Synthetic assets must be active for trading

### Best Practices
- Regularly audit authorized minters
- Monitor revenue pool balances
- Validate synthetic asset prices before major trades
- Implement additional access controls for production environments

### Potential Risks
- **Centralization**: Owner has significant control over token supply
- **Price manipulation**: Asset creators can update prices unilaterally
- **Revenue pool dependency**: Selling assets depends on pool liquidity

## 🧪 Testing

The project includes comprehensive unit tests using Vitest and Clarinet SDK:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request

## 📄 License

ISC License - see LICENSE file for details

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Development Tool](https://github.com/hirosystems/clarinet)
- [SIP-010 Fungible Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)

---

*Built with ❤️ for the GameFi ecosystem*