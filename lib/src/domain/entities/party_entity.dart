import '../../core/extensions/digits.dart';
import '../../core/extensions/search_text.dart';
import 'money.dart';

/// Who the shop trades with. Eggs go out to a [dukan], which then owes the
/// shop. Eggs come in from a [farm], which the shop then owes.
enum PartyType { dukan, farm }

/// A dukan or a farm.
final class PartyEntity {
  const PartyEntity({
    required this.id,
    required this.type,
    required this.name,
    required this.phone,
    required this.note,
    required this.openingDue,
  });

  final String id;
  final PartyType type;
  final String name;

  /// As the user typed it; empty when not given.
  final String phone;
  final String note;

  /// What was already due when the party was added to the app.
  final Money openingDue;

  bool get hasPhone => phone.isNotEmpty;

  /// Whether [query] is part of the name, the phone number or the note.
  bool matches(String query) {
    final needle = query.toSearchText();

    return [
      name,
      phone,
      note,
    ].any((text) => text.toSearchText().contains(needle));
  }

  /// The number in the form WhatsApp links need, or null without one.
  String? get whatsAppNumber => PhoneNumber.toInternational(phone);
}

/// The phone number rules for Bangladesh.
abstract final class PhoneNumber {
  static final _separators = RegExp(r'[\s\-()+]');
  static final _local = RegExp(r'^01\d{9}$');
  static final _international = RegExp(r'^[1-9]\d{9,14}$');

  /// `01712-345678` becomes `8801712345678`. A number that already has a
  /// country code is kept. Null when it is not a phone number.
  static String? toInternational(String phone) {
    var digits = phone.toAsciiDigits().replaceAll(_separators, '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (_local.hasMatch(digits)) return '88$digits';

    return _international.hasMatch(digits) ? digits : null;
  }

  static bool isValid(String phone) => toInternational(phone) != null;
}
