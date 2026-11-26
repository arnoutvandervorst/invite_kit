import 'package:flutter_test/flutter_test.dart';
import 'package:invite_kit/invite_kit.dart';

void main() {
  test('distinctPhoneNumbers drops empties and spacing repeats', () {
    expect(distinctPhoneNumbers(['06-12 34 56 78', '0612345678', '', '+31 6 12345678', ' - ']), [
      '06-12 34 56 78',
      '+31 6 12345678',
    ]);
    expect(distinctPhoneNumbers(null), isEmpty);
  });

  test('ContactPick.onlyNumber only for exactly one', () {
    expect(const ContactPick(name: 'A', numbers: ['1']).onlyNumber, '1');
    expect(const ContactPick(name: 'A', numbers: []).onlyNumber, isNull);
    expect(const ContactPick(name: 'A', numbers: ['1', '2']).onlyNumber, isNull);
  });

  test('smsInviteUri encodes the body', () {
    expect(smsInviteUri(phoneNumber: '+31612345678', body: 'Hi & https://example.com/i/Ab12Cd').toString(),
        'sms:+31612345678?body=Hi%20%26%20https%3A%2F%2Fexample.com%2Fi%2FAb12Cd');
  });

  test('chat flow ranks invalid, self, blocked, connected, loading, pending, ready', () {
    InviteFlowStatus s({
      bool loaded = true,
      bool valid = true,
      bool self = false,
      bool blocked = false,
      bool connected = false,
      bool pending = false,
      bool matched = false,
    }) => chatInviteFlowStatus(
      isLoaded: loaded,
      isPhoneValid: valid,
      isSelf: self,
      isBlocked: blocked,
      alreadyConnected: connected,
      hasPendingInvite: pending,
      hasMatchedUser: matched,
    );
    expect(s(valid: false, self: true, loaded: false), InviteFlowStatus.invalidPhone);
    expect(s(self: true, blocked: true), InviteFlowStatus.self);
    expect(s(blocked: true, connected: true), InviteFlowStatus.blocked);
    expect(s(connected: true, loaded: false), InviteFlowStatus.alreadyConnected);
    expect(s(loaded: false, matched: false), InviteFlowStatus.loading);
    expect(s(pending: true, matched: true), InviteFlowStatus.invitePending);
    expect(s(matched: true), InviteFlowStatus.canCreate);
    expect(s(), InviteFlowStatus.canSend);
    expect(InviteFlowStatus.canSend.isReady, isTrue);
    expect(InviteFlowStatus.loading.isReady, isFalse);
  });

  test('group flow: member before loading, full group refuses add', () {
    InviteFlowStatus s({bool loaded = true, bool member = false, bool matched = false, bool room = true}) =>
        groupInviteFlowStatus(
          isLoaded: loaded,
          isPhoneValid: true,
          isSelf: false,
          alreadyMember: member,
          hasPendingInvite: false,
          hasMatchedUser: matched,
          groupHasRoom: room,
        );
    expect(s(member: true, loaded: false), InviteFlowStatus.alreadyMember);
    expect(s(loaded: false), InviteFlowStatus.loading);
    expect(s(matched: true), InviteFlowStatus.canAdd);
    expect(s(matched: true, room: false), InviteFlowStatus.groupFull);
  });

  group('PhoneNumberState', () {
    test('national number reads in the region of the own number', () {
      final state = PhoneNumberState(ownPhoneNumber: () => '+31612345678');
      state.input.value = '06-12 34 56 78';
      expect(state.isValid.value, isTrue);
      expect(state.e164.value, '+31612345678');
      expect(state.regionCode.value, 'NL');
      state.dispose();
    });

    test('explicit default region wins; + input carries its own', () {
      final state = PhoneNumberState(ownPhoneNumber: () => '+31612345678');
      state.defaultRegion.value = 'BE';
      state.input.value = '0470 12 34 56';
      expect(state.e164.value, '+32470123456');
      state.input.value = '+31 6 12345678';
      expect(state.e164.value, '+31612345678');
      state.dispose();
    });

    test('match against a comparison number', () {
      final state = PhoneNumberState(ownPhoneNumber: () => '+31612345678');
      state.input.value = '0612345678';
      state.comparisonPhoneNumber.value = '+31612345678';
      expect(state.isPhoneNumberMatch.value, isTrue);
      state.input.value = 'nonsense';
      expect(state.isValid.value, isFalse);
      expect(state.isPhoneNumberMatch.value, isFalse);
      state.dispose();
    });
  });
}
