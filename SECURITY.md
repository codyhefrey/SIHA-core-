# Security Policy

## Status

SIHA Core is experimental software. It has not been represented as independently audited or production-ready.

## Reporting a vulnerability

Do not publish exploitable vulnerability details in a public issue. Contact the repository owner through a private GitHub security advisory if that feature is enabled, or use the private contact channel listed on the project profile.

Include:
- A concise impact assessment.
- Affected commit, file, and component.
- Reproduction steps or a proof of concept that does not endanger third-party funds.
- Any suggested mitigation.

Do not include secrets, personal data, or third-party credentials in reports.

## Scope

Security review should consider authorization, external calls, re-entrancy, token behavior, arithmetic, oracle assumptions, slippage, transaction ordering, flash-loan repayment, denial of service, and emergency controls.

## Responsible disclosure

Allow maintainers reasonable time to investigate and coordinate a fix before public disclosure. Do not test against live systems or assets without explicit authorization.
