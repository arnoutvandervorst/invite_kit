import 'package:country_code_picker/country_code_picker.dart';
import 'package:dlibphonenumber/dlibphonenumber.dart';
import 'package:flutter/widgets.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Reactive phone-number parser and formatter for invite and sign-in flows.
///
/// A number typed without a country code is read in the region of the
/// viewer's own number ([ownPhoneNumber], E.164), else [defaultRegion], else
/// the device locale.
class PhoneNumberState {
  static final phoneNumberUtil = PhoneNumberUtil.instance;

  final Signal<String> input = Signal('');
  final Signal<String?> defaultRegion = Signal(null);
  final Signal<String?> comparisonPhoneNumber = Signal(null);

  //* Computed signals
  late final Computed<PhoneNumber?> phoneNumber;
  late final Computed<String?> regionCode;
  late final Computed<bool> isValid;
  late final Computed<String?> e164;
  late final Computed<String?> international;
  late final Computed<String?> national;
  late final Computed<String?> rfc3966;
  late final Computed<String?> dialCode;
  late final Computed<CountryCode?> countryCode;
  late final Computed<String?> nationalPhoneNumber;
  late final Computed<bool> isPhoneNumberMatch;

  /// The signed-in viewer's own number in E.164, or null (signed out, none).
  final String? Function() ownPhoneNumber;

  static String? _none() => null;

  PhoneNumberState({String? Function()? ownPhoneNumber}) : ownPhoneNumber = ownPhoneNumber ?? _none {
    phoneNumber = computed(() {
      if (input.value.isEmpty) return null;

      //* Parse with the region from the input or from the viewer's own number
      try {
        final parsedNumber = phoneNumberUtil.parse(input.value, regionCode.value);

        if (phoneNumberUtil.isValidNumber(parsedNumber)) {
          return parsedNumber;
        }
      } catch (e) {
        return null;
      }

      return null;
    }, options: ComputedOptions(name: 'PhoneNumberState.phoneNumber'));

    regionCode = computed(() {
      //* If there is no default region and the input doesn't start with a +, try to infer the region from the viewer's own number
      if (defaultRegion.value == null && !input.value.startsWith('+')) {
        try {
          //* The viewer's own number is verified by the sign-in, so valid.
          final myPhoneNumber = this.ownPhoneNumber() ?? '';
          if (myPhoneNumber.isNotEmpty) {
            if (myPhoneNumber.startsWith('+') == false) {
              //* If the phone number doesn't start with a +, we can't reliably parse it without a region, so we return null
              return null;
            }

            //* Parse without a region, since the phone number should be in E.164 format (starts with + and country code)
            final myParsedNumber = phoneNumberUtil.parse(myPhoneNumber, null);
            return phoneNumberUtil.getRegionCodeForCountryCode(myParsedNumber.countryCode);
          }
        } catch (e) {
          // If parsing fails, we can ignore the error and fallback to default region detection
        }
      }

      //* A "+"-prefixed input carries its own country code — the region stays
      //* undetermined on purpose (the country picker shows none).
      if (input.value.startsWith('+')) return defaultRegion.value;

      //* Fallback: explicit default region, else the device locale. Contact
      //* numbers usually arrive as national strings ("06-12 34 56 78"); before
      //* the locale fallback they were "invalid" whenever the viewer's own
      //* E.164 number hadn't streamed in yet. Read through WidgetsBinding so
      //* tests can override the locale.
      return defaultRegion.value ?? WidgetsBinding.instance.platformDispatcher.locale.countryCode;
    }, options: ComputedOptions(name: 'PhoneNumberState.regionCode'));

    isValid = computed(() {
      final number = phoneNumber.value;
      return number != null && phoneNumberUtil.isValidNumber(number);
    }, options: ComputedOptions(name: 'PhoneNumberState.isValid'));

    e164 = computed(() {
      final number = phoneNumber.value;
      return number != null ? phoneNumberUtil.format(number, PhoneNumberFormat.e164) : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.e164'));

    international = computed(() {
      final number = phoneNumber.value;
      return number != null ? phoneNumberUtil.format(number, PhoneNumberFormat.international) : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.international'));

    national = computed(() {
      final number = phoneNumber.value;
      return number != null ? phoneNumberUtil.format(number, PhoneNumberFormat.national) : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.national'));

    rfc3966 = computed(() {
      final number = phoneNumber.value;
      return number != null ? phoneNumberUtil.format(number, PhoneNumberFormat.rfc3966) : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.rfc3966'));

    dialCode = computed(() {
      final number = phoneNumber.value;
      return number != null ? '+${number.countryCode.toString()}' : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.dialCode'));

    countryCode = computed(() {
      final regionCodeValue = regionCode.value;
      if (regionCodeValue == null) return null;
      return CountryCode.fromCountryCode(regionCodeValue);
    }, options: ComputedOptions(name: 'PhoneNumberState.countryCode'));

    nationalPhoneNumber = computed(() {
      final number = phoneNumber.value;
      return number != null ? phoneNumberUtil.format(number, PhoneNumberFormat.national) : null;
    }, options: ComputedOptions(name: 'PhoneNumberState.nationalPhoneNumber'));

    isPhoneNumberMatch = computed(() {
      final number = phoneNumber.value;
      final comparison = comparisonPhoneNumber.value;
      if (number == null || comparison == null) return false;
      final parsedComparison = phoneNumberUtil.parse(comparison, regionCode.value);
      return phoneNumberUtil.isNumberMatch(number, parsedComparison) == MatchType.exactMatch;
    }, options: ComputedOptions(name: 'PhoneNumberState.isPhoneNumberMatch'));
  }

  /// Disposes the input and computed phone-number signals.
  void dispose() {
    comparisonPhoneNumber.dispose();
    countryCode.dispose();
    defaultRegion.dispose();
    dialCode.dispose();
    e164.dispose();
    input.dispose();
    international.dispose();
    isPhoneNumberMatch.dispose();
    isValid.dispose();
    national.dispose();
    nationalPhoneNumber.dispose();
    phoneNumber.dispose();
    regionCode.dispose();
    rfc3966.dispose();
  }
}
