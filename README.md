# SIHA Core

SIHA Core is the public smart-contract foundation of SIHA, an independent blockchain engineering initiative developing modular infrastructure for decentralized finance. Arbitrum is the initial target network.

## Scope

This repository is intended for public, reviewable on-chain components, including:

- Solidity contract foundations and protocol interfaces.
- Flash-loan workflow primitives and integration adapters.
- Transaction validation and execution boundaries.
- Unit, integration, fuzz, and invariant tests.
- Reproducible development tooling and technical documentation.

Only components approved for public release belong here. Proprietary opportunity intelligence, strategy optimization, private risk models, operational credentials, and internal infrastructure remain outside this repository.

## Development status

**Experimental. Not audited. Not approved for production use.**

The presence of an interface or example does not mean an integration is complete or safe. No deployment, audit, profitability, or production-readiness claim is made here. Local tests and simulations must be clearly distinguished from testnet and mainnet execution.

## Development

The intended Solidity workflow uses Foundry. Install Foundry, then run:

```bash
forge build
forge test
```

These commands become meaningful once the contract and test suites are populated. Do not treat an empty or incomplete test suite as evidence of correctness.

## Security

Do not commit private keys, seed phrases, API tokens, RPC credentials, or other secrets. Review [SECURITY.md](SECURITY.md) before reporting a vulnerability. Do not use real funds with experimental contracts.

## Contributions

Contributions must include tests, document assumptions and failure modes, and pass security and licensing review. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

A license must be explicitly selected and added before the repository is represented as permissively licensed. Until then, all rights are reserved by the respective copyright holder.
