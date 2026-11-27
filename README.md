# invite_kit

The client side of chat and group invites, kept in one place so a fix lands
once: building and reading invite links, the accept rules, inviting a
contact by phone number, a QR code and a QR scanner.

See [CHANGELOG.md](CHANGELOG.md); versions are git tags with a GitHub release. The kit never touches the database; each app keeps its models,
its accept and create states, its pages and its texts.

- `InviteFacts` (`lib/src/invite_facts.dart`): what the rules need from an invite. The app's invite models implement it.
- `InviteUses` (`invite_facts.dart`): an invite more than one person may accept (a group QR), with `maxUses`, `useCount` and `usedBy`; implement it next to `InviteFacts` when the model has those fields.
- Accept rules (`invite_accept_rules.dart`): `InviteAcceptBlock`, `chatInviteAcceptBlock`, `groupInviteAcceptBlock`, `isPendingInviteFor`. Pure; the order of the gates decides what the accept page says.
- `reusableInvite` (`invite_reuse.dart`): the open link a sharer may hand out again instead of writing a new one.
- `InviteLinks` (`invite_links.dart`): short, connect, chat and group links with the paths an app shipped with; `target` reads a scanned QR, `inviteCode` a typed or pasted code.
- Inviting a contact (`invite_flow.dart`, `contact_pick.dart`, `phone_number_state.dart`): `InviteFlowStatus` with `chatInviteFlowStatus` / `groupInviteFlowStatus` (the one ranking the status chip, card and buttons read), `pickContact` (the phone's picker; the app asks which number when there are several), `distinctPhoneNumbers`, `smsInviteUri`, and `PhoneNumberState` (parse, validate and format; a national number reads in the region of the viewer's own number, else the default region, else the device locale).
- `InviteQr` (`invite_qr.dart`): a QR code, dark on white with a quiet zone.
- `QrScanView<T>` (`qr_scan_view.dart`): a square camera view that reports the first code `read` accepts. The app adds the sheet, the texts and the permission texts (iOS `NSCameraUsageDescription`, `NSContactsUsageDescription`).

## Use

```yaml
dependencies:
  invite_kit:
    git:
      url: https://github.com/<owner>/invite_kit.git
      ref: v0.3.0
```

A fix here reaches an app when that app raises `ref`.

## Check

```bash
flutter pub get
flutter analyze
flutter test
```
