import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:invite_kit/invite_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a connect link carries letters and digits only', () {
    const links = InviteLinks(domain: 'example.com', chatPath: 'chat', groupPath: 'group');
    expect(links.target('https://example.com/connect/%2F%2F'), isNull);
    expect(links.target('https://example.com/connect/AB_12'), isNull);
    expect(links.target('https://example.com/connect/ab-12 cd'), const ConnectTarget('AB12CD'));
  });

  test('a comparison number that does not parse matches nothing instead of throwing', () {
    final state = PhoneNumberState();
    state.input.value = '+31612345678';
    state.comparisonPhoneNumber.value = '0612345678';
    expect(state.isPhoneNumberMatch.value, isFalse);
    state.dispose();
  });

  testWidgets('a locale region the country list does not know gives no country, not a crash', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('es', '419');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final state = PhoneNumberState();
    state.input.value = '612345678';
    expect(state.regionCode.value, '419');
    expect(state.countryCode.value, isNull);
    expect(state.isValid.value, isFalse);
    state.dispose();
  });
}
