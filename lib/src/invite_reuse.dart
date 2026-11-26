import 'invite_facts.dart';

/// The first invite in [live] the sharer may hand out again, or null to make
/// a fresh one. Only an open link (no target), still usable, that [matches]
/// (for example: the same immutable flags as a new one would get).
///
/// Handing out one link again instead of a new document per tap on Share
/// keeps one invite per sharer and saves a write.
T? reusableInvite<T extends InviteFacts>(Iterable<T> live, {bool Function(T invite)? matches, DateTime? now}) {
  for (final invite in live) {
    if (invite.targetUserId.isNotEmpty || !invite.usableAt(now)) continue;
    if (matches == null || matches(invite)) return invite;
  }
  return null;
}
