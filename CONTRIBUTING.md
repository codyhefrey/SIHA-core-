# Contributing

SIHA Core accepts contributions to its deliberately public components.

## Requirements

- Open an issue or design discussion before substantial changes.
- Keep pull requests focused and explain the security assumptions.
- Include tests for new behavior and regression tests for fixes.
- Document external protocol assumptions, token behavior, and failure paths.
- Do not submit credentials, private keys, seed phrases, proprietary strategy logic, or confidential operational data.
- Confirm that contributed code and dependencies are compatible with the repository's selected license.

## Review

All contributions require maintainer review. Smart-contract changes require security-focused review in addition to ordinary code review. Passing CI does not constitute a security audit or production approval.

## Development commands

```bash
forge fmt --check
forge build
forge test
```

These checks should be run after the Foundry project and tests have been populated.
