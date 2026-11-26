/// What the accept rules need to know about an invite. The app's invite
/// models implement it; the kit never reads or writes the database.
abstract interface class InviteFacts {
  /// The uid of whoever made the invite.
  String get createdBy;

  /// The uid the invite is addressed to; empty for an open link.
  String get targetUserId;

  /// How long the link is valid. Null: no end.
  DateTime? get expiresAt;

  /// When it was accepted. Null: not yet. A single-use invite is done once
  /// accepted; a multi-use one ([InviteUses]) never sets it.
  DateTime? get consumedAt;
}

/// An invite more than one person may accept (a group QR shown in a room):
/// up to [maxUses] people, counted as they join. An app's invite model
/// implements this next to [InviteFacts] when it has the fields; a
/// [maxUses] of 0 is a single-use invite.
abstract interface class InviteUses {
  /// How many people may accept; 0 means single-use.
  int get maxUses;

  /// How many accepted so far.
  int get useCount;

  /// Who accepted, so nobody counts twice.
  List<String> get usedBy;
}

/// Derived facts of a multi-use invite.
extension InviteUsesState on InviteUses {
  bool get multiUse => maxUses > 0;

  /// Every place taken.
  bool get full => multiUse && useCount >= maxUses;

  int get usesLeft => multiUse ? (maxUses - useCount).clamp(0, maxUses) : 0;
}

/// Derived facts, at [now] (the clock by default).
extension InviteFactsState on InviteFacts {
  bool expiredAt([DateTime? now]) => expiresAt?.isBefore(now ?? DateTime.now()) ?? false;

  bool get consumed => consumedAt != null;

  /// Not accepted yet (a multi-use invite: a place left) and not expired.
  bool usableAt([DateTime? now]) {
    final uses = this is InviteUses ? this as InviteUses : null;
    final done = uses != null && uses.multiUse ? uses.full : consumed;
    return !done && !expiredAt(now);
  }
}
