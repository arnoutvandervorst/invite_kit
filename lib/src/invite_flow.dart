/// Where inviting one contact stands: the one ranking that the status chip,
/// the status card and the action buttons all read, so they never disagree.
/// The app gives each a title and an icon.
enum InviteFlowStatus {
  loading,
  invalidPhone,
  self,
  blocked,
  alreadyConnected,
  alreadyMember,
  groupFull,
  invitePending,

  /// No account behind the number: send a link.
  canSend,

  /// Chat: an account behind the number; open the chat now.
  canCreate,

  /// Group: an account behind the number; invite them in the app.
  canAdd;

  bool get isReady => this == canSend || this == canCreate || this == canAdd;
}

/// A chat with the contact behind a phone number.
///
/// Not loaded ranks before the ready states: an unknown account while the
/// lookup runs is "unknown", not "no account". Treating it as the latter
/// once let an SMS invite go to someone who already had an account.
InviteFlowStatus chatInviteFlowStatus({
  required bool isLoaded,
  required bool isPhoneValid,
  required bool isSelf,
  required bool isBlocked,
  required bool alreadyConnected,
  required bool hasPendingInvite,
  required bool hasMatchedUser,
}) {
  if (!isPhoneValid) return InviteFlowStatus.invalidPhone;
  if (isSelf) return InviteFlowStatus.self;
  if (isBlocked) return InviteFlowStatus.blocked;
  if (alreadyConnected) return InviteFlowStatus.alreadyConnected;
  if (!isLoaded) return InviteFlowStatus.loading;
  if (hasPendingInvite) return InviteFlowStatus.invitePending;
  if (hasMatchedUser) return InviteFlowStatus.canCreate;
  return InviteFlowStatus.canSend;
}

/// A group invite for the contact behind a phone number.
InviteFlowStatus groupInviteFlowStatus({
  required bool isLoaded,
  required bool isPhoneValid,
  required bool isSelf,
  required bool alreadyMember,
  required bool hasPendingInvite,
  required bool hasMatchedUser,
  required bool groupHasRoom,
}) {
  if (!isPhoneValid) return InviteFlowStatus.invalidPhone;
  if (isSelf) return InviteFlowStatus.self;
  if (alreadyMember) return InviteFlowStatus.alreadyMember;
  if (!isLoaded) return InviteFlowStatus.loading;
  if (hasPendingInvite) return InviteFlowStatus.invitePending;
  if (hasMatchedUser) return groupHasRoom ? InviteFlowStatus.canAdd : InviteFlowStatus.groupFull;
  return InviteFlowStatus.canSend;
}
