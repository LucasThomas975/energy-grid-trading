# Energy Grid Trading Platform

A decentralized peer-to-peer renewable energy trading platform built on Stacks blockchain using Clarity smart contracts. This system enables households with solar panels and other renewable energy sources to sell excess power directly to neighbors, creating local energy microgrids with dynamic pricing and grid coordination.

## Overview

The Energy Grid Trading Platform consists of two core smart contracts that work together to create a comprehensive renewable energy marketplace:

### 1. Energy Marketplace Contract
The marketplace contract connects energy producers with consumers, facilitating peer-to-peer energy transactions with the following features:

- **Dynamic Pricing**: Real-time price adjustments based on supply and demand conditions
- **Smart Meter Integration**: Tracks energy generation and consumption from IoT devices
- **Buyer-Seller Matching**: Optimizes matches based on price, proximity, and renewable preferences
- **Real-time Settlement**: Sub-hourly billing cycles for near-instant transaction settlement
- **Net Metering**: Handles grid imports/exports with utility companies
- **Forecasting Tools**: Predicts generation and consumption using weather data and historical patterns

### 2. Grid Coordinator Contract
The grid coordinator manages grid stability and distributed energy resources:

- **Demand Response Programs**: Incentivizes consumption during high renewable production periods
- **Battery Storage Management**: Coordinates storage systems to balance supply and demand
- **Virtual Power Plants**: Aggregates distributed resources for large-scale grid services
- **Carbon Credit Issuance**: Issues tradeable credits for verified renewable energy generation
- **Regulatory Compliance**: Ensures adherence to electricity market rules and interconnection agreements
- **Grid Health Monitoring**: Tracks voltage, frequency, and load balancing across the network
- **Community Solar Programs**: Enables multiple households to share benefits of collective installations

## Features

- **Decentralized Energy Trading**: Peer-to-peer transactions without centralized intermediaries
- **Transparent Pricing**: Blockchain-based price discovery and settlement
- **Renewable Energy Incentives**: Carbon credits and dynamic pricing favor green energy
- **Grid Stability**: Automated demand response and storage coordination
- **Local Energy Communities**: Microgrids that keep energy local and reduce transmission losses
- **Smart Contract Automation**: Trustless execution of energy trades and settlements

## Technology Stack

- **Blockchain**: Stacks (Bitcoin-secured)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Integration**: Smart meters, IoT devices, weather APIs

## Use Cases

1. **Residential Solar Producers**: Homeowners sell excess solar generation to neighbors
2. **Community Energy Cooperatives**: Groups pool resources and share renewable energy
3. **Electric Vehicle Charging**: Vehicle-to-grid services during peak demand
4. **Battery Storage Operators**: Arbitrage opportunities through grid services
5. **Carbon Credit Trading**: Monetize environmental benefits of renewable generation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd energy-grid-trading

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Contract Deployment
```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Architecture

The system uses two independent contracts that interact with external systems:

```
┌─────────────────────────┐
│  Energy Marketplace     │
│  - Listing management   │
│  - Order matching       │
│  - Price calculation    │
│  - Settlement           │
└─────────────────────────┘

┌─────────────────────────┐
│  Grid Coordinator       │
│  - Demand response      │
│  - Storage coordination │
│  - Carbon credits       │
│  - Grid monitoring      │
└─────────────────────────┘
```

## Security Considerations

- All transactions are atomic and verifiable on-chain
- Smart contracts are immutable once deployed
- Access controls prevent unauthorized operations
- Energy data verified through cryptographic proofs

## Roadmap

- [ ] Phase 1: Core marketplace and grid coordination functionality
- [ ] Phase 2: Integration with major smart meter providers
- [ ] Phase 3: Mobile app for consumers and producers
- [ ] Phase 4: Cross-chain bridges for multi-blockchain support
- [ ] Phase 5: AI-powered forecasting and optimization

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests for any enhancements.

## License

MIT License - see LICENSE file for details

## Contact

For questions, issues, or partnerships, please open an issue on GitHub.

---

**Note**: This platform is designed to complement, not replace, existing utility infrastructure. All installations must comply with local electrical codes and utility interconnection requirements.
