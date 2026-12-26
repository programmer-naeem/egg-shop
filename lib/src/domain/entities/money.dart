import '../../core/extensions/digits.dart';

/// An amount of taka, held as whole paisa.
///
/// WHY: 0.1 + 0.2 is not 0.3 in a `double`. A ledger adds thousands of
/// amounts, so it counts in the smallest coin and never rounds.
extension type const Money(int paisa) {
  const Money.taka(int taka) : this(taka * 100);

  static const Money zero = Money(0);

  static final _pattern = RegExp(r'^(\d{1,10})(?:\.(\d{1,2}))?$');

  /// Reads what a person typed: Bangla or ASCII digits, optional commas,
  /// at most two decimals. Returns null for anything else.
  static Money? tryParse(String text) {
    final cleaned = text.toAsciiDigits().replaceAll(',', '').trim();
    final match = _pattern.firstMatch(cleaned);
    if (match == null) return null;

    final taka = int.parse(match.group(1)!);
    final paisa = int.parse((match.group(2) ?? '').padRight(2, '0'));

    return Money(taka * 100 + paisa);
  }

  bool get isZero => paisa == 0;
  bool get isPositive => paisa > 0;
  bool get isNegative => paisa < 0;
  Money get abs => Money(paisa.abs());

  Money operator +(Money other) => Money(paisa + other.paisa);
  Money operator -(Money other) => Money(paisa - other.paisa);
  Money operator *(int count) => Money(paisa * count);
}
