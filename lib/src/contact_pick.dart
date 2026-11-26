import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';

/// A contact picked from the phone's address book.
class ContactPick {
  final String name;

  /// De-duplicated on digits, in the address book's order.
  final List<String> numbers;

  const ContactPick({required this.name, required this.numbers});

  /// The number to invite without asking: the only one. Null with none (say
  /// the contact has no number) or several (let the person choose).
  String? get onlyNumber => numbers.length == 1 ? numbers.first : null;
}

/// [numbers] without empties and without repeats that differ only in
/// spacing or punctuation.
List<String> distinctPhoneNumbers(Iterable<String>? numbers) {
  final seen = <String>{};
  final result = <String>[];
  for (final number in numbers ?? const <String>[]) {
    final digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty || !seen.add(digits)) continue;
    result.add(number);
  }
  return result;
}

/// Opens the phone's own contact picker. Null when the person closes it.
///
/// It picks the contact, not one of its numbers: the system's "pick a
/// number" dialog is a bare list without context that testers did not
/// understand. The app asks itself when [ContactPick.onlyNumber] is null and
/// there are numbers.
Future<ContactPick?> pickContact() async {
  final contact = await FlutterNativeContactPicker().selectContact();
  if (contact == null) return null;
  return ContactPick(name: contact.fullName ?? '', numbers: distinctPhoneNumbers(contact.phoneNumbers));
}

/// An `sms:` link that opens the messages app to [phoneNumber] with [body].
Uri smsInviteUri({required String phoneNumber, required String body}) =>
    Uri.tryParse('sms:$phoneNumber?body=${Uri.encodeComponent(body)}') ?? Uri();
