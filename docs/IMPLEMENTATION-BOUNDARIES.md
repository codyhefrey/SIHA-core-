# Implementation Boundaries: Flash-Loan Receiver v0.1

## Included
- Aave V3 PoolAddressesProvider interface and runtime Pool lookup.
- Owner-only loan initiation.
- Per-asset enablement, maximum amount, and maximum premium basis points.
- A single active-loan guard.
- Callback validation for the current Pool, initiator, asset, and amount.
- Exact repayment approval after checking the receiver balance.
- Owner-controlled pause.
- Mock-based unit tests and Foundry CI.

## Deliberately excluded
- Swap routing, arbitrage logic, liquidation logic, or profitability strategy.
- Arbitrary target calls, delegate calls, or user-supplied executable payloads.
- Automatic token withdrawals or treasury transfers.
- Production deployment scripts and mainnet enablement.
- Oracle-dependent valuation or off-chain opportunity scoring.

## Economic limitation
This first receiver is a protocol-integration and control-flow prototype, not a profitable flash-loan product. It does not execute a trading strategy. To pass repayment, the receiver must already hold enough of the borrowed asset to cover the premium. The next engineering stage must introduce a separately reviewed strategy boundary and prove balance-sheet and slippage invariants before any live execution is considered.

## Network configuration
The Aave V3 Arbitrum One PoolAddressesProvider is documented as:
0xa97684ead0e402dC232d5A977953DF7ECBaB3CDb

The contract does not embed this address. Deployments must supply a provider address explicitly, and deployment tooling must verify chain ID and provider code before use. The Pool is resolved at runtime through getPool().

## Release gate
No mainnet release until code review, fuzz/invariant coverage, fork tests against a pinned block, dependency review, independent security assessment, deployment verification, monitoring, and incident-response procedures are complete.
