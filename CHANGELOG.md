# Changelog

All notable changes to this package. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the package uses [semantic versioning](https://semver.org/) (pre-1.0: a minor bump may break the API). Each version is a git tag (`vX.Y.Z`) with a GitHub release.

## [0.3.0] - 2026-11-27
### Fixed
- `PhoneNumberState.countryCode` is null for a region the country list does not know (a device locale such as es-419) instead of throwing.
- `PhoneNumberState.isPhoneNumberMatch` is false for a comparison number that does not parse instead of throwing.
- `InviteLinks.target` accepts a connect code of letters and digits only (4 to 16), as it does a short id.
- `QrScanView` reports a foreign code once through `onForeign`, not on every camera frame.
### Removed
- `PhoneNumberState.nationalPhoneNumber`: it was the same as `national`.

## [0.2.0] - 2026-11-26
### Added
- `InviteUses` (`maxUses`, `useCount`, `usedBy`) with `multiUse`, `full` and `usesLeft`: an invite more than one person may accept, such as a group QR shown in a room. An app's model implements it next to `InviteFacts`; nothing changes for apps that don't.
- `InviteAcceptBlock.full`: every place of a multi-use invite is taken. Someone who already accepted it gets `consumed`.
### Changed
- `usableAt` counts a multi-use invite as usable until it is full or expired.
- `reusableInvite` never hands out a multi-use invite as a share link.

## [0.1.0] - 2026-11-26
### Added
- Invite links: build and parse chat, group and connect links on the app's own domain and paths (`InviteLinks`).
- Accept rules and the invite flow states (`InviteFlowStatus`), with an offline queue and a failure log.
- Reuse of an open invite instead of a new one, a preview before accepting, and a reward hook.
- Contact invites (phone contacts) and pasting an invite code.
- A QR code to show and a scanner to read one.

[0.2.0]: https://github.com/arnoutvandervorst/invite_kit/releases/tag/v0.2.0
[0.1.0]: https://github.com/arnoutvandervorst/invite_kit/releases/tag/v0.1.0
