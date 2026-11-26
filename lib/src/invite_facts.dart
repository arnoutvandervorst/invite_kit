/// What the accept rules need to know about an invite. The app's invite
/// models implement it; the kit never reads or writes the database.
abstract interface class InviteFacts {
  /// The uid of whoever made the invite.
  String get createdBy;

  /// The uid the invite is addressed to; empty for an open link.
  String get targetUserId;

  /// How long the link is valid. Null: no end.
  DateTime? get expiresAt;

  /// When it was accepted. Null: not yet. Invites are single-use.
  DateTime? get consumedAt;
}

/// Derived facts, at [now] (the clock by default).
extension InviteFactsState on InviteFacts {
  bool expiredAt([DateTime? now]) => expiresAt?.isBefore(now ?? DateTime.now()) ?? false;

  bool get consumed => consumedAt != null;

  /// Not accepted yet and not expired.
  bool usableAt([DateTime? now]) => !consumed && !expiredAt(now);
}
