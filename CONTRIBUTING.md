# Contributing to ST OS

Thanks for your interest in ST OS. The project is in its foundation stage, so clear proposals and small, reviewable changes are especially valuable.

## Before you start

1. Read the README and [architecture](docs/architecture.md).
2. Search existing issues before opening a new one.
3. For major changes, open an issue describing the problem, proposed solution, trade-offs, and affected hardware.
4. Never include passwords, API tokens, private keys, personal data, or copyrighted assets without permission.

## Development expectations

- Prefer upstream, maintained components.
- Keep changes small and explain why they are needed.
- Include test instructions and results.
- Avoid privileged commands in scripts unless strictly necessary.
- Never run installation or partitioning commands against a real machine as part of routine tests.
- Test image and installer changes in a disposable virtual machine first.
- Document hardware-specific behavior and known limitations.

## Commit messages

Use concise imperative messages, for example:

- `docs: define initial desktop architecture`
- `build: add reproducible image configuration`
- `desktop: add launcher prototype`

## Pull requests

A pull request should include:

- What changed and why
- How it was tested
- Screenshots for visible UI changes
- Hardware / VM details when relevant
- Known limitations and follow-up work
