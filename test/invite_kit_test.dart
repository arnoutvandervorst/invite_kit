import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invite_kit/invite_kit.dart';

class _Invite implements InviteFacts {
  @override
  final String createdBy = 'a';
  @override
  final String targetUserId;
  @override
  final DateTime? expiresAt;
  @override
  final DateTime? consumedAt;
  final bool flag;

  _Invite({this.targetUserId = '', this.expiresAt, this.consumedAt, this.flag = false});
}

class _GroupQr extends _Invite implements InviteUses {
  @override
  final int maxUses;
  @override
  final int useCount;
  @override
  final List<String> usedBy;

  _GroupQr({required this.maxUses, this.useCount = 0, this.usedBy = const [], super.expiresAt});
}

final _now = DateTime(2026, 11, 26, 12);
final _later = _now.add(const Duration(hours: 1));
final _earlier = _now.subtract(const Duration(hours: 1));

void main() {
  group('accept rules', () {
    InviteAcceptBlock chat(_Invite? invite, {String? me = 'b', bool connected = false, bool named = true}) =>
        chatInviteAcceptBlock(
          invite: invite,
          currentUserId: me,
          alreadyConnected: connected,
          inviterNameLoaded: named,
          now: _now,
        );
    InviteAcceptBlock grp(_Invite? invite, {String? me = 'b', bool resolved = true, bool member = false}) =>
        groupInviteAcceptBlock(invite: invite, currentUserId: me, groupResolved: resolved, alreadyMember: member, now: _now);

    test('chat ladder in order', () {
      expect(chat(null), InviteAcceptBlock.missing);
      expect(chat(_Invite(expiresAt: _earlier, consumedAt: _earlier)), InviteAcceptBlock.expired);
      expect(chat(_Invite(consumedAt: _earlier, targetUserId: 'c')), InviteAcceptBlock.consumed);
      expect(chat(_Invite(targetUserId: 'c'), me: 'a'), InviteAcceptBlock.notTargeted);
      expect(chat(_Invite(targetUserId: 'c'), me: null), InviteAcceptBlock.notTargeted);
      expect(chat(_Invite(), me: 'a', connected: true), InviteAcceptBlock.ownInvite);
      expect(chat(_Invite(), connected: true, named: false), InviteAcceptBlock.alreadyConnected);
      expect(chat(_Invite(), named: false), InviteAcceptBlock.inviterUnknown);
      expect(chat(_Invite(expiresAt: _later, targetUserId: 'b')), InviteAcceptBlock.none);
    });

    test('group ladder in order', () {
      expect(grp(null), InviteAcceptBlock.missing);
      expect(grp(_Invite(expiresAt: _earlier)), InviteAcceptBlock.expired);
      expect(grp(_Invite(consumedAt: _earlier)), InviteAcceptBlock.consumed);
      expect(grp(_Invite(targetUserId: 'c'), resolved: false), InviteAcceptBlock.notTargeted);
      expect(grp(_Invite(), resolved: false, member: true), InviteAcceptBlock.groupUnresolved);
      expect(grp(_Invite(), me: 'a', member: true), InviteAcceptBlock.alreadyMember);
      expect(grp(_Invite(), me: 'a'), InviteAcceptBlock.ownInvite);
      expect(grp(_Invite(targetUserId: 'b')), InviteAcceptBlock.none);
    });

    test('pending needs target, no use and a future end', () {
      expect(isPendingInviteFor(_Invite(targetUserId: 'b', expiresAt: _later), 'b', now: _now), isTrue);
      expect(isPendingInviteFor(_Invite(targetUserId: 'b'), 'b', now: _now), isFalse);
      expect(isPendingInviteFor(_Invite(targetUserId: 'b', expiresAt: _earlier), 'b', now: _now), isFalse);
      expect(isPendingInviteFor(_Invite(targetUserId: 'b', expiresAt: _later, consumedAt: _now), 'b', now: _now), isFalse);
      expect(isPendingInviteFor(_Invite(targetUserId: 'c', expiresAt: _later), 'b', now: _now), isFalse);
    });
  });

  test('reusableInvite skips targeted, used, expired and non-matching', () {
    final open = _Invite(expiresAt: _later, flag: true);
    final live = [
      _Invite(targetUserId: 'c', expiresAt: _later, flag: true),
      _Invite(consumedAt: _now, flag: true),
      _Invite(expiresAt: _earlier, flag: true),
      _Invite(expiresAt: _later),
      open,
    ];
    expect(reusableInvite(live, matches: (i) => i.flag, now: _now), same(open));
    expect(reusableInvite(live, matches: (i) => !i.flag, now: _now), same(live[3]));
    expect(reusableInvite(<_Invite>[], now: _now), isNull);
  });

  group('InviteLinks', () {
    const links = InviteLinks(domain: 'example.com', chatPath: 'chat', groupPath: 'invite');

    test('builds links, short first', () {
      expect(links.connect('AB12CD'), 'https://example.com/connect/AB12CD');
      expect(links.chatInvite(id: 'x1'), 'https://example.com/chat/x1');
      expect(links.chatInvite(id: 'x1', shortId: 'Ab12Cd'), 'https://example.com/i/Ab12Cd');
      expect(links.groupInvite(id: 'x1'), 'https://example.com/invite/x1');
    });

    test('target reads only its own short and connect links', () {
      expect(links.target('https://example.com/connect/ab-12 cd'), const ConnectTarget('AB12CD'));
      expect(links.target(' https://www.example.com/i/Ab12Cd '), const ShortInviteTarget('Ab12Cd'));
      expect(links.target('https://other.com/i/Ab12Cd'), isNull);
      expect(links.target('ftp://example.com/i/Ab12Cd'), isNull);
      expect(links.target('https://example.com/i/Ab12Cd/more'), isNull);
      expect(links.target('https://example.com/chat/x1'), isNull);
      expect(links.target('https://example.com/i/a!'), isNull);
      expect(links.target('just text'), isNull);
    });

    test('inviteCode finds the short id in typed or pasted text', () {
      expect(links.inviteCode(' Ab12Cd '), 'Ab12Cd');
      expect(links.inviteCode('Join me: https://example.com/i/Ab12Cd see you'), 'Ab12Cd');
      expect(links.inviteCode('https://example.com/start?code=Zx98Yw'), 'Zx98Yw');
      expect(links.inviteCode(''), isNull);
      expect(links.inviteCode('no code here!'), isNull);
    });

    test('custom paths keep shipped links working', () {
      const other = InviteLinks(domain: 'example.org', chatPath: 'chat-invite', groupPath: 'group-invite', shortPath: 's');
      expect(other.group('g'), 'https://example.org/group-invite/g');
      expect(other.target('https://example.org/s/Ab12Cd'), const ShortInviteTarget('Ab12Cd'));
      expect(other.target('https://example.org/i/Ab12Cd'), isNull);
    });
  });

  testWidgets('InviteQr paints with its label', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: InviteQr(data: 'https://example.com/connect/AB12CD', size: 120, semanticsLabel: 'code')),
      ),
    );
    expect(find.bySemanticsLabel('code'), findsOneWidget);
    expect(tester.getSize(find.byType(InviteQr)), const Size(144, 144));
  });

  group('multi-use invite (a group QR)', () {
    InviteAcceptBlock join(_Invite invite, {String me = 'b'}) => groupInviteAcceptBlock(
      invite: invite,
      currentUserId: me,
      groupResolved: true,
      alreadyMember: false,
      now: _now,
    );

    test('accepts while places are left, once per person; full when all are taken', () {
      expect(join(_GroupQr(maxUses: 3, useCount: 2, usedBy: ['x', 'y'], expiresAt: _later)), InviteAcceptBlock.none);
      expect(join(_GroupQr(maxUses: 3, useCount: 2, usedBy: ['x', 'b'], expiresAt: _later)), InviteAcceptBlock.consumed);
      expect(join(_GroupQr(maxUses: 2, useCount: 2, usedBy: ['x', 'y'], expiresAt: _later)), InviteAcceptBlock.full);
      expect(join(_GroupQr(maxUses: 5, expiresAt: _earlier)), InviteAcceptBlock.expired);
    });

    test('usable until full or expired; never reused as a share link', () {
      final open = _GroupQr(maxUses: 3, useCount: 1, expiresAt: _later);
      expect(open.usableAt(_now), isTrue);
      expect(open.usesLeft, 2);
      expect(_GroupQr(maxUses: 3, useCount: 3, expiresAt: _later).usableAt(_now), isFalse);
      expect(reusableInvite<_Invite>([open], now: _now), isNull);
      expect(_GroupQr(maxUses: 0, expiresAt: _later).multiUse, isFalse);
    });
  });
}
