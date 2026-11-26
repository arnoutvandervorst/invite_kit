# Changelog

All notable changes to this package. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the package uses [semantic versioning](https://semver.org/) (pre-1.0: a minor bump may break the API). Each version is a git tag (`vX.Y.Z`) with a GitHub release.

## [0.1.0] - 2026-11-26
### Added
- Invite links: build and parse chat, group and connect links on the app's own domain and paths (`InviteLinks`).
- Accept rules and the invite flow states (`InviteFlowStatus`), with an offline queue and a failure log.
- Reuse of an open invite instead of a new one, a preview before accepting, and a reward hook.
- Contact invites (phone contacts) and pasting an invite code.
- A QR code to show and a scanner to read one.

[0.1.0]: https://github.com/arnoutvandervorst/invite_kit/releases/tag/v0.1.0
