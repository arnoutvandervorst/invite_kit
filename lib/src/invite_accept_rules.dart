import 'invite_facts.dart';

/// Why an invite cannot be accepted right now, or [none] when it can.
///
/// The accept ladders are pure functions over facts the app's accept states
/// already resolve (the invite, the viewer, the connection or membership,
/// whether the inviter's name loaded). The order of the gates decides what
/// the screen says, so it is unit-tested without a database.
enum InviteAcceptBlock {
  none,

  /// The invite has not loaded (or does not exist).
  missing,
  expired,

  /// Single-use: accepted once, by anyone. Multi-use: accepted by you before.
  consumed,

  /// Multi-use: every place is taken.
  full,

  /// Addressed to someone else. An empty `targetUserId` is an open link.
  notTargeted,
  ownInvite,
  alreadyConnected,

  /// Chat: the new chat is named after the inviter; wait for the name.
  inviterUnknown,

  /// Group: membership cannot be judged before the group resolves.
  groupUnresolved,
  alreadyMember,
}

/// Whether [targetUserId] addresses [currentUserId]. Empty target = open link.
bool inviteTargets(String targetUserId, String? currentUserId) {
  if (targetUserId.isEmpty) return true;
  if (currentUserId == null) return false;
  return targetUserId == currentUserId;
}

InviteAcceptBlock chatInviteAcceptBlock({
  required InviteFacts? invite,
  required String? currentUserId,
  required bool alreadyConnected,
  required bool inviterNameLoaded,
  DateTime? now,
}) {
  if (invite == null) return InviteAcceptBlock.missing;
  if (invite.expiredAt(now)) return InviteAcceptBlock.expired;
  if (invite.consumed) return InviteAcceptBlock.consumed;
  if (!inviteTargets(invite.targetUserId, currentUserId)) return InviteAcceptBlock.notTargeted;
  if (currentUserId != null && invite.createdBy == currentUserId) return InviteAcceptBlock.ownInvite;
  if (alreadyConnected) return InviteAcceptBlock.alreadyConnected;
  if (!inviterNameLoaded) return InviteAcceptBlock.inviterUnknown;
  return InviteAcceptBlock.none;
}

InviteAcceptBlock groupInviteAcceptBlock({
  required InviteFacts? invite,
  required String? currentUserId,
  required bool groupResolved,
  required bool alreadyMember,
  DateTime? now,
}) {
  if (invite == null) return InviteAcceptBlock.missing;
  if (invite.expiredAt(now)) return InviteAcceptBlock.expired;
  if (invite.consumed) return InviteAcceptBlock.consumed;
  //* A multi-use invite (a group QR): nobody twice, and not past its places.
  final uses = invite is InviteUses ? invite as InviteUses : null;
  if (uses != null && uses.multiUse) {
    if (currentUserId != null && uses.usedBy.contains(currentUserId)) return InviteAcceptBlock.consumed;
    if (uses.full) return InviteAcceptBlock.full;
  }
  //* As in the chat ladder: a targeted invite is for its target only.
  if (!inviteTargets(invite.targetUserId, currentUserId)) return InviteAcceptBlock.notTargeted;
  if (!groupResolved) return InviteAcceptBlock.groupUnresolved;
  if (alreadyMember) return InviteAcceptBlock.alreadyMember;
  if (currentUserId != null && invite.createdBy == currentUserId) return InviteAcceptBlock.ownInvite;
  return InviteAcceptBlock.none;
}

/// An invite that still counts as pending for [targetUserId]: addressed to
/// them, unused and unexpired. An invite without an end never counts: a
/// pending list must empty out on its own.
bool isPendingInviteFor(InviteFacts invite, String targetUserId, {DateTime? now}) {
  final at = now ?? DateTime.now();
  return invite.targetUserId == targetUserId &&
      !invite.consumed &&
      invite.expiresAt != null &&
      invite.expiresAt!.isAfter(at);
}
