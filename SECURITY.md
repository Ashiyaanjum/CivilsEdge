# Security Policy

## Supported versions
Security fixes are applied to the latest version on the default branch. Older APKs distributed outside Google Play may not receive updates.

## Reporting a vulnerability
Do not publish secrets, signing keys, passwords, personal data or exploitable vulnerability details in public issues. Contact the repository owner privately through GitHub's security reporting feature if it is enabled, or use a verified private contact channel supplied by the publisher.

## Release secrets
Android signing keys, passwords and Google Play service-account credentials must be stored as GitHub Actions secrets. They must never be committed to this repository or included in build artifacts. Rotate credentials if exposure is suspected.
