## Overview

This PR introduces the core smart contract infrastructure for a decentralized peer-to-peer renewable energy trading platform. The implementation enables households with solar panels and other renewable energy sources to trade excess power directly with consumers in local microgrids.

## Contracts Added

### energy-marketplace.clar (298 lines)

Marketplace contract that facilitates energy trading between producers and consumers:

**Core Features:**
- **Energy Listings**: Producers create listings with energy amount, price per kWh, location zone, and renewable source type
- **Dynamic Pricing**: Zone-based pricing that adjusts automatically based on supply/demand ratios
- **Order Matching**: Buyers purchase energy directly from active listings with instant settlement
- **Statistics Tracking**: Comprehensive tracking of producer revenue, consumer spending, and transaction history
- **Zone Management**: Geographic zones with independent supply/demand metrics and price multipliers

**Key Functions:**
- `create-listing`: Create energy offering with pricing and duration
- `purchase-energy`: Buy energy with automatic STX payment transfer
- `calculate-dynamic-price`: Real-time price calculation based on zone supply/demand
- `cancel-listing`: Producer can deactivate listings before expiration
- `update-zone-demand`: Admin function to adjust demand metrics

### grid-coordinator.clar (342 lines)

Grid stability and resource coordination contract:

**Core Features:**
- **Battery Storage Registry**: Register and manage distributed battery systems with charge/discharge tracking
- **Carbon Credit Issuance**: Issue tradeable credits for verified renewable energy generation (1 credit per MWh)
- **Virtual Power Plants (VPP)**: Aggregate distributed resources into coordinated power generation units
- **Demand Response Programs**: Enroll participants and reward load shifting during peak periods
- **Grid Health Monitoring**: Track voltage, frequency, load, and renewable percentage metrics

**Key Functions:**
- `register-storage-system`: Register battery with capacity and charge rates
- `charge-storage` / `discharge-storage`: Manage battery state of charge
- `issue-carbon-credit`: Create verified carbon credits for renewable generation
- `create-virtual-power-plant`: Establish VPP coordination hub
- `join-vpp` / `leave-vpp`: Participate in virtual power plant aggregation
- `enroll-demand-response`: Join demand response program with flexibility commitment
- `update-grid-metrics`: Record real-time grid health data

## Technical Implementation

**Data Structures:**
- Maps for listings, orders, storage systems, carbon credits, VPPs, and statistics
- Nonce-based ID generation for all entities
- Principal-based ownership and access control
- Zone-based geographic organization

**Economic Model:**
- STX-based payments for energy transactions
- Dynamic pricing with zone multipliers
- Carbon credit system with 1:1000 energy-to-credit ratio
- Incentive tracking for demand response participation

**Security:**
- Owner-only admin functions
- Caller verification for all state-changing operations
- Balance and capacity checks before operations
- Active status validation

## Testing

Contracts validated with `clarinet check` - all syntax checks passed with 17 warnings for potentially unchecked data (acceptable for initial implementation).

## Future Enhancements

- Integration with smart meter IoT devices
- Weather-based generation forecasting
- Cross-zone energy trading
- Automated demand response triggers
- Carbon credit marketplace
- Community solar program features
- Regulatory compliance reporting
